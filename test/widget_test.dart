import 'package:flutter_test/flutter_test.dart';

import 'package:arabic_puzzle/cubits/game/game_cubit.dart';
import 'package:arabic_puzzle/cubits/game/game_state.dart';
import 'package:arabic_puzzle/data/word_repository.dart';
import 'package:arabic_puzzle/models/game_type.dart';
import 'package:arabic_puzzle/services/tts_service.dart';

class _FakeTtsService implements TtsService {
  final List<String> spoken = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  group('WordRepository', () {
    final repo = WordRepository();

    test('getWords returns words sorted by ascending difficulty', () {
      final animals = repo.getWords('حيوانات');

      expect(animals, isNotEmpty);
      for (var i = 1; i < animals.length; i++) {
        expect(
          animals[i].difficulty,
          greaterThanOrEqualTo(animals[i - 1].difficulty),
        );
      }
    });

    test('getDistractors excludes the target word and stays in category', () {
      final target = repo.getWords('حيوانات').first;
      final distractors = repo.getDistractors(target, count: 3);

      expect(distractors, hasLength(3));
      expect(distractors.any((w) => w.word == target.word), isFalse);
      expect(distractors.every((w) => w.category == target.category), isTrue);
    });

    test('findById resolves known categories and returns null otherwise', () {
      expect(repo.findById('animals')?.name, 'حيوانات');
      expect(repo.findById('non_existent'), isNull);
    });
  });

  group('GameCubit', () {
    late _FakeTtsService tts;
    late GameCubit cubit;

    setUp(() {
      tts = _FakeTtsService();
      cubit = GameCubit(tts: tts, repo: WordRepository());
    });

    tearDown(() async {
      await cubit.close();
    });

    test('startGame emits GamePlaying and speakCurrentWord speaks the prompt', () async {
      cubit.startGame(category: 'حيوانات', type: GameType.wordAssembly);

      expect(cubit.state, isA<GamePlaying>());
      final playing = cubit.state as GamePlaying;
      expect(playing.category, 'حيوانات');
      expect(playing.lives, GameConstants.maxLives);

      await cubit.speakCurrentWord();
      expect(tts.spoken, [playing.word.word]);
    });

    test('tapTile and tapSlot move letters between pool and slots', () {
      cubit.startGame(category: 'حيوانات', type: GameType.wordAssembly);
      final initial = cubit.state as GamePlaying;
      final firstLetter = initial.pool.first;

      cubit.tapTile(0);
      final afterTapTile = cubit.state as GamePlaying;
      expect(afterTapTile.slots.first, firstLetter);
      expect(afterTapTile.pool.first, isEmpty);

      cubit.tapSlot(0);
      final afterTapSlot = cubit.state as GamePlaying;
      expect(afterTapSlot.slots.first, isNull);
      expect(afterTapSlot.pool.first, firstLetter);
    });
  });
}
