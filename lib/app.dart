import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/app/app_cubit.dart';
import 'cubits/app/app_state.dart';
import 'cubits/game/game_cubit.dart';
import 'data/word_repository.dart';
import 'services/audio_service.dart';
import 'services/tts_service.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/game_screen.dart';
import 'ui/theme.dart';

class ArabicPuzzleApp extends StatelessWidget {
  final AudioService   audioService;
  final TtsService     ttsService;
  final WordRepository wordRepository;

  const ArabicPuzzleApp({
    super.key,
    required this.audioService,
    required this.ttsService,
    required this.wordRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AppCubit()..initialize(),
        ),
        BlocProvider(
          create: (_) => GameCubit(tts: ttsService, repo: wordRepository),
        ),
      ],
      child: MaterialApp(
        title:                    'لعبة الكلمات العربية',
        debugShowCheckedModeBanner: false,
        theme:                    AppTheme.materialTheme(),
        home: BlocConsumer<AppCubit, AppState>(
          // Start game in GameCubit when AppCubit says so
          listener: (ctx, appState) {
            if (appState is AppInGame) {
              ctx.read<GameCubit>().startGame(
                category: appState.category,
                type:     appState.gameType,
              );
            }
          },
          builder: (ctx, appState) {
            Widget screen = switch (appState) {
              AppSplash()                => const SplashScreen(),
              AppHome(:final stats)      => HomeScreen(stats: stats),
              AppInGame()                => GameScreen(audioService: audioService),
            };

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 520),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              // Use a key derived from screen type to animate on change
              child: KeyedSubtree(
                key: ValueKey(appState.runtimeType),
                child: screen,
              ),
            );
          },
        ),
      ),
    );
  }
}
