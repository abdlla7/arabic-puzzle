import 'package:equatable/equatable.dart';
import '../../models/player_stats.dart';
import '../../models/game_type.dart';

sealed class AppState extends Equatable {
  const AppState();
}

class AppSplash extends AppState {
  const AppSplash();
  @override List<Object?> get props => [];
}

class AppHome extends AppState {
  final PlayerStats stats;
  const AppHome({required this.stats});
  @override List<Object?> get props => [stats.totalScore, stats.totalStars, stats.wordsCompleted];
}

class AppInGame extends AppState {
  final String   category;
  final GameType gameType;
  const AppInGame({required this.category, required this.gameType});
  @override List<Object?> get props => [category, gameType];
}
