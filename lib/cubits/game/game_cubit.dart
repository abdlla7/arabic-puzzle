import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/word_repository.dart';
import '../../models/game_type.dart';
import '../../models/word_model.dart';
import '../../services/tts_service.dart';
import 'game_state.dart';

/// The UI reads state via BlocBuilder / BlocConsumer;
/// side-effects (audio, animations) are triggered in BlocListener — NOT here.
class GameCubit extends Cubit<GameState> {
  GameCubit({required this._tts, required this._repo})
      : super(const GameInitial());

  // ── deps ──────────────────────────────────────────────────────────────────
  final TtsService     _tts;
  final WordRepository _repo;
  final Random         _rng = Random();

  // ── Arabic distractor pool ─────────────────────────────────────────────────
  static const _arabic =
      'أبتثجحخدذرزسشصضطظعغفقكلمنهوي';

  // ── tile colours ──────────────────────────────────────────────────────────
  static const _tileColors = [
    Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D),
    Color(0xFFA78BFA), Color(0xFF34D399), Color(0xFFFF9A5C),
    Color(0xFF60A5FA), Color(0xFFF472B6), Color(0xFF6EE7B7),
    Color(0xFFFBBF24),
  ];

  // ── session state (in-memory, NOT in Cubit state) ─────────────────────────
  late List<WordModel> _deck;
  late String          _category;
  late GameType        _gameType;
  int _levelIndex          = 0;
  int _lives               = GameConstants.maxLives;
  int _sessionScore        = 0;
  int _sessionBestStreak   = 0;
  int _sessionWords        = 0;
  int _sessionStars        = 0;
  int _currentStreak       = 0;
  Timer? _timer;

  // ── public session stats (for home-button exit) ───────────────────────────
  int get sessionScore      => _sessionScore;
  int get sessionBestStreak => _sessionBestStreak;
  int get sessionWords      => _sessionWords;
  int get sessionStars      => _sessionStars;

  // ══════════════════════════════════════════════════════════════════════════
  //  PUBLIC API
  // ══════════════════════════════════════════════════════════════════════════

  void startGame({required String category, required GameType type}) {
    _timer?.cancel();
    _category       = category;
    _gameType       = type;
    _lives          = GameConstants.maxLives;
    _sessionScore   = 0;
    _sessionBestStreak = 0;
    _sessionWords   = 0;
    _sessionStars   = 0;
    _currentStreak  = 0;
    _levelIndex     = 0;
    _deck           = _repo.getWords(category)..shuffle();
    _loadLevel();
  }

  /// Called when user taps a letter tile (wordAssembly / missingLetter).
  void tapTile(int index) {
    final s = state;
    if (s is! GamePlaying) return;
    if (s.pool[index].isEmpty) return;

    final firstEmpty = s.slots.indexWhere((sl) => sl == null);
    if (firstEmpty == -1) return;

    final newSlots = List<String?>.from(s.slots)..[firstEmpty] = s.pool[index];
    final newPool  = List<String>.from(s.pool)..[index] = '';
    emit(s.copyWith(slots: newSlots, pool: newPool));

    if (!newSlots.any((sl) => sl == null)) _evaluateSlots(s.copyWith(slots: newSlots, pool: newPool));
  }

  /// Called when user taps a filled slot — returns letter to pool.
  void tapSlot(int slotIndex) {
    final s = state;
    if (s is! GamePlaying) return;
    if (s.slots[slotIndex] == null) return;

    // Find which pool cell the letter came from
    final letter = s.slots[slotIndex]!;
    final newSlots = List<String?>.from(s.slots)..[slotIndex] = null;
    final newPool  = List<String>.from(s.pool);
    // Return letter to first matching empty pool cell
    final poolIdx  = newPool.indexWhere((l) => l.isEmpty);
    if (poolIdx != -1) newPool[poolIdx] = letter;
    emit(s.copyWith(slots: newSlots, pool: newPool));
  }

  /// Called when user taps an emoji option (soundToPicture).
  void tapPictureChoice(WordModel choice) {
    final s = state;
    if (s is! GamePlaying) return;
    if (s.gameType != GameType.soundToPicture) return;

    choice.word == s.word.word ? _onCorrect(s) : _onWrong(s);
  }

  /// Reveal the next correct letter.
  void useHint() {
    final s = state;
    if (s is! GamePlaying || s.hintsLeft <= 0) return;
    if (s.gameType == GameType.soundToPicture) return;

    final chars = (s.gameType == GameType.wordAssembly)
        ? s.word.word.split('')
        : [s.word.word.split('')[s.missingLetterIndex!]];

    final firstEmpty = s.slots.indexWhere((sl) => sl == null);
    if (firstEmpty == -1) return;

    final correctLetter = s.gameType == GameType.wordAssembly
        ? chars[firstEmpty]
        : chars[0];

    final poolIdx = s.pool.indexWhere((l) => l == correctLetter);
    if (poolIdx == -1) return;

    final newPool  = List<String>.from(s.pool)..[poolIdx] = '';
    final newSlots = List<String?>.from(s.slots)..[firstEmpty] = correctLetter;
    emit(s.copyWith(slots: newSlots, pool: newPool, hintsLeft: s.hintsLeft - 1));

    if (!newSlots.any((sl) => sl == null)) {
      _evaluateSlots(s.copyWith(slots: newSlots, pool: newPool, hintsLeft: s.hintsLeft - 1));
    }
  }

  /// Advance to the next word.
  void nextLevel() {
    _levelIndex++;
    if (_levelIndex >= _deck.length) {
      _deck.shuffle();
      _levelIndex = 0;
    }
    _loadLevel();
  }

  /// Retry the current category from scratch.
  void retryGame() => startGame(category: _category, type: _gameType);

  /// Abort the current game (used by home button exit).
  void exitGame() {
    _timer?.cancel();
    emit(const GameInitial());
  }

  /// Re-speak the current word (for soundToPicture or user request).
  Future<void> speakCurrentWord() async {
    final s = state;
    if (s is GamePlaying) await _tts.speak(s.word.word);
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  INTERNAL
  // ══════════════════════════════════════════════════════════════════════════

  void _loadLevel() {
    _timer?.cancel();
    final word  = _deck[_levelIndex];
    final chars = word.word.split('');

    List<String?>    slots;
    List<String>     pool;
    List<WordModel>? pictureChoices;
    int?             missingIdx;

    switch (_gameType) {
      case GameType.wordAssembly:
        slots = List.filled(chars.length, null);
        pool  = [...chars, ..._randomDistractors(chars)]..shuffle();

      case GameType.missingLetter:
        missingIdx = _rng.nextInt(chars.length);
        slots      = [null];
        pool       = [chars[missingIdx], ..._randomDistractors([chars[missingIdx]])]
          ..shuffle();

      case GameType.soundToPicture:
        slots          = [null];
        pool           = [];
        pictureChoices = [..._repo.getDistractors(word, count: 3), word]
          ..shuffle();
    }

    final colors = List.generate(
      pool.length,
      (i) => _tileColors[_rng.nextInt(_tileColors.length)],
    );

    emit(GamePlaying(
      word:               word,
      gameType:           _gameType,
      slots:              slots,
      pool:               pool,
      tileColors:         colors,
      lives:              _lives,
      score:              _sessionScore,
      streak:             _currentStreak,
      secondsLeft:        GameConstants.timerSecs,
      hintsLeft:          GameConstants.maxHints,
      level:              _levelIndex,
      category:           _category,
      missingLetterIndex: missingIdx,
      pictureChoices:     pictureChoices,
    ));

    _startTimer();

    if (_gameType == GameType.soundToPicture) {
      Future.microtask(() => _tts.speak(word.word));
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer t) {
    final s = state;
    if (s is! GamePlaying) { t.cancel(); return; }
    final secs = s.secondsLeft - 1;
    if (secs <= 0) {
      t.cancel();
      _onTimeout(s);
    } else {
      emit(s.copyWith(secondsLeft: secs));
    }
  }

  void _onTimeout(GamePlaying s) {
    _currentStreak = 0;
    _lives--;
    if (_lives <= 0) {
      _emitGameOver(s);
    } else {
      emit(GameWrong(
        word: s.word, gameType: s.gameType,
        livesRemaining: _lives, score: _sessionScore,
        category: _category, wasTimeout: true,
      ));
      _scheduleResume(s, lives: _lives);
    }
  }

  void _evaluateSlots(GamePlaying s) {
    final answer = s.gameType == GameType.wordAssembly
        ? s.slots.join()
        : s.slots[0] ?? '';
    final correct = s.gameType == GameType.wordAssembly
        ? s.word.word
        : s.word.word.split('')[s.missingLetterIndex!];

    answer == correct ? _onCorrect(s) : _onWrong(s);
  }

  Future<void> _onCorrect(GamePlaying s) async {
    _timer?.cancel();
    _currentStreak++;

    final timeBonus = s.secondsLeft > 22 ? 50 : s.secondsLeft > 12 ? 25 : 0;
    final perfBonus = s.hintsLeft == GameConstants.maxHints ? 20 : 0;
    final pts       = (100 * s.streakMult).round() + timeBonus + perfBonus;

    final stars = s.secondsLeft > (GameConstants.timerSecs * 0.55).round() &&
            s.hintsLeft == GameConstants.maxHints
        ? 3
        : s.secondsLeft > (GameConstants.timerSecs * 0.2).round()
            ? 2
            : 1;

    _sessionScore += pts;
    _sessionStars += stars;
    _sessionWords++;
    if (_currentStreak > _sessionBestStreak) _sessionBestStreak = _currentStreak;

    emit(GameCorrect(
      word:          s.word,
      gameType:      s.gameType,
      pointsGained:  pts,
      starsEarned:   stars,
      achievement:   _achievement(s, stars),
      totalScore:    _sessionScore,
      streak:        _currentStreak,
      level:         _levelIndex,
      category:      _category,
    ));

    await _tts.speak(s.word.word);
  }

  void _onWrong(GamePlaying s) {
    _timer?.cancel();
    _currentStreak = 0;
    _lives--;
    if (_lives <= 0) {
      _emitGameOver(s);
      return;
    }
    emit(GameWrong(
      word: s.word, gameType: s.gameType,
      livesRemaining: _lives, score: _sessionScore,
      category: _category,
    ));
    _scheduleResume(s, lives: _lives);
  }

  void _scheduleResume(GamePlaying s, {required int lives}) {
    Future.delayed(const Duration(milliseconds: 850), () {
      if (isClosed) return;
      final clearedPool  = List<String>.from(s.pool);
      final clearedSlots = List<String?>.from(s.slots);
      // Return all placed letters back to pool
      for (var i = 0; i < clearedSlots.length; i++) {
        if (clearedSlots[i] != null) {
          final pi = clearedPool.indexWhere((l) => l.isEmpty);
          if (pi != -1) clearedPool[pi] = clearedSlots[i]!;
          clearedSlots[i] = null;
        }
      }
      final restored = s.copyWith(
        slots: clearedSlots,
        pool: clearedPool,
        lives: lives,
        streak: 0,
        secondsLeft: max(10, GameConstants.timerSecs ~/ 2),
      );
      emit(restored);
      _startTimer();
    });
  }

  void _emitGameOver(GamePlaying s) {
    emit(GameOver(
      sessionScore:      _sessionScore,
      sessionStars:      _sessionStars,
      sessionBestStreak: _sessionBestStreak,
      sessionWords:      _sessionWords,
      category:          _category,
      gameType:          _gameType,
    ));
  }

  List<String> _randomDistractors(List<String> exclude) {
    final pool = _arabic.split('').where((c) => !exclude.contains(c)).toList()
      ..shuffle();
    return pool.take(min(exclude.length, 4)).toList();
  }

  String? _achievement(GamePlaying s, int stars) {
    if (s.secondsLeft >= GameConstants.timerSecs - 8 && stars == 3) return '⚡ سريع البرق!';
    if (stars == 3)              return '💎 إجابة مثالية!';
    if (_currentStreak == 3)    return '🔥 على النار! ×3';
    if (_currentStreak == 5)    return '🚀 لا يُوقف! ×5';
    if (_currentStreak == 10)   return '👑 أسطوري! ×10';
    if (_sessionWords == 9)     return '🧠 عبقري! 10 كلمات';
    return null;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
