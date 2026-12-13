import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../models/word_model.dart';
import '../../models/game_type.dart';

sealed class GameState extends Equatable {
  const GameState();
}

// ─── Idle ──────────────────────────────────────────────────────────────────
class GameInitial extends GameState {
  const GameInitial();
  @override List<Object?> get props => [];
}

// ─── Active round ──────────────────────────────────────────────────────────
class GamePlaying extends GameState {
  final WordModel word;
  final GameType gameType;

  // Letter-based modes (wordAssembly, missingLetter)
  final List<String?> slots;      // null = empty slot
  final List<String>  pool;       // empty string = tile already used
  final List<Color>   tileColors; // per-tile colour, stable across a round

  // missingLetter only
  final int? missingLetterIndex;  // which letter in the word is hidden

  // soundToPicture only
  final List<WordModel>? pictureChoices; // 4 options incl. correct word

  // Common round state
  final int lives;
  final int score;
  final int streak;
  final int secondsLeft;
  final int hintsLeft;
  final int level;
  final String category;

  const GamePlaying({
    required this.word,
    required this.gameType,
    required this.slots,
    required this.pool,
    required this.tileColors,
    required this.lives,
    required this.score,
    required this.streak,
    required this.secondsLeft,
    required this.hintsLeft,
    required this.level,
    required this.category,
    this.missingLetterIndex,
    this.pictureChoices,
  });

  double get timerPct => secondsLeft / GameConstants.timerSecs;

  double get streakMult {
    if (streak >= 10) return 4.0;
    if (streak >= 7)  return 3.0;
    if (streak >= 4)  return 2.0;
    if (streak >= 2)  return 1.5;
    return 1.0;
  }

  String get streakLabel {
    final m = streakMult;
    if (m == 1.0) return '';
    return '×${m % 1 == 0 ? m.toInt() : m.toStringAsFixed(1)}';
  }

  GamePlaying copyWith({
    WordModel?       word,
    GameType?        gameType,
    List<String?>?   slots,
    List<String>?    pool,
    List<Color>?     tileColors,
    int?             lives,
    int?             score,
    int?             streak,
    int?             secondsLeft,
    int?             hintsLeft,
    int?             level,
    String?          category,
    Object?          missingLetterIndex = _sentinel,
    Object?          pictureChoices     = _sentinel,
  }) =>
      GamePlaying(
        word:               word           ?? this.word,
        gameType:           gameType        ?? this.gameType,
        slots:              slots           ?? this.slots,
        pool:               pool            ?? this.pool,
        tileColors:         tileColors      ?? this.tileColors,
        lives:              lives           ?? this.lives,
        score:              score           ?? this.score,
        streak:             streak          ?? this.streak,
        secondsLeft:        secondsLeft     ?? this.secondsLeft,
        hintsLeft:          hintsLeft       ?? this.hintsLeft,
        level:              level           ?? this.level,
        category:           category        ?? this.category,
        missingLetterIndex: identical(missingLetterIndex, _sentinel)
            ? this.missingLetterIndex
            : missingLetterIndex as int?,
        pictureChoices: identical(pictureChoices, _sentinel)
            ? this.pictureChoices
            : pictureChoices as List<WordModel>?,
      );

  static const _sentinel = Object();

  @override
  List<Object?> get props => [
        word, gameType, slots, pool, lives, score,
        streak, secondsLeft, hintsLeft, level, category,
      ];
}

// ─── Correct answer ────────────────────────────────────────────────────────
class GameCorrect extends GameState {
  final WordModel word;
  final GameType  gameType;
  final int       pointsGained;
  final int       starsEarned;   // 1–3
  final String?   achievement;   // badge text or null
  final int       totalScore;    // cumulative score after this answer
  final int       streak;
  final int       level;
  final String    category;

  const GameCorrect({
    required this.word,
    required this.gameType,
    required this.pointsGained,
    required this.starsEarned,
    required this.totalScore,
    required this.streak,
    required this.level,
    required this.category,
    this.achievement,
  });

  @override
  List<Object?> get props => [word, pointsGained, starsEarned, totalScore, streak];
}

// ─── Wrong answer / timeout ────────────────────────────────────────────────
class GameWrong extends GameState {
  final WordModel word;
  final GameType  gameType;
  final int       livesRemaining;
  final int       score;
  final String    category;
  final bool      wasTimeout;

  const GameWrong({
    required this.word,
    required this.gameType,
    required this.livesRemaining,
    required this.score,
    required this.category,
    this.wasTimeout = false,
  });

  @override
  List<Object?> get props => [word, livesRemaining, wasTimeout];
}

// ─── Game over ──────────────────────────────────────────────────────────────
class GameOver extends GameState {
  final int    sessionScore;
  final int    sessionStars;
  final int    sessionBestStreak;
  final int    sessionWords;
  final String category;
  final GameType gameType;

  const GameOver({
    required this.sessionScore,
    required this.sessionStars,
    required this.sessionBestStreak,
    required this.sessionWords,
    required this.category,
    required this.gameType,
  });

  @override
  List<Object?> get props => [sessionScore, sessionBestStreak, sessionWords];
}

// ─── Shared constants ──────────────────────────────────────────────────────
abstract final class GameConstants {
  static const int timerSecs = 35;
  static const int maxLives  = 3;
  static const int maxHints  = 2;
}
