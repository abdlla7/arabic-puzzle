/// Aggregated stats accumulated across the current app session.
class PlayerStats {
  final int totalScore;
  final int totalStars;
  final int bestStreak;
  final int wordsCompleted;

  const PlayerStats({
    this.totalScore = 0,
    this.totalStars = 0,
    this.bestStreak = 0,
    this.wordsCompleted = 0,
  });

  PlayerStats copyWith({
    int? totalScore,
    int? totalStars,
    int? bestStreak,
    int? wordsCompleted,
  }) =>
      PlayerStats(
        totalScore: totalScore ?? this.totalScore,
        totalStars: totalStars ?? this.totalStars,
        bestStreak: bestStreak ?? this.bestStreak,
        wordsCompleted: wordsCompleted ?? this.wordsCompleted,
      );

  PlayerStats mergeGameResult({
    required int sessionScore,
    required int sessionStars,
    required int sessionBestStreak,
    required int sessionWords,
  }) =>
      PlayerStats(
        totalScore: totalScore + sessionScore,
        totalStars: totalStars + sessionStars,
        bestStreak: sessionBestStreak > bestStreak ? sessionBestStreak : bestStreak,
        wordsCompleted: wordsCompleted + sessionWords,
      );
}
