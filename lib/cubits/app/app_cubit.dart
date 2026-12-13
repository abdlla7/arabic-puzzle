import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/game_type.dart';
import '../../models/player_stats.dart';
import 'app_state.dart';

/// Manages top-level navigation and session-wide PlayerStats.
class AppCubit extends Cubit<AppState> {
  AppCubit() : super(const AppSplash());

  PlayerStats _stats = const PlayerStats();
  PlayerStats get stats => _stats;

  /// Show splash, then auto-navigate to home after [delay].
  void initialize({Duration delay = const Duration(milliseconds: 2600)}) {
    Future.delayed(delay, () {
      if (!isClosed) emit(AppHome(stats: _stats));
    });
  }

  /// Navigate into a game.
  void playCategory({required String category, required GameType gameType}) {
    emit(AppInGame(category: category, gameType: gameType));
  }

  /// Return to home screen, optionally merging game session stats.
  void returnHome({
    int sessionScore = 0,
    int sessionStars = 0,
    int sessionBestStreak = 0,
    int sessionWords = 0,
  }) {
    _stats = _stats.mergeGameResult(
      sessionScore:      sessionScore,
      sessionStars:      sessionStars,
      sessionBestStreak: sessionBestStreak,
      sessionWords:      sessionWords,
    );
    emit(AppHome(stats: _stats));
  }
}
