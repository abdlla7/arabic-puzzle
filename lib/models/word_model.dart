import 'package:equatable/equatable.dart';

/// A single vocabulary entry used across all game modes.
class WordModel extends Equatable {
  final String word;
  final String emoji;
  final String category;

  /// 1 = easy (≤3 letters), 2 = medium (4-5), 3 = hard (6+)
  final int difficulty;

  const WordModel({
    required this.word,
    required this.emoji,
    required this.category,
    this.difficulty = 1,
  });

  @override
  List<Object?> get props => [word, emoji, category];
}
