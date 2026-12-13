import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/app/app_cubit.dart';
import '../../cubits/game/game_cubit.dart';
import '../../cubits/game/game_state.dart';
import '../../data/word_repository.dart';
import '../../models/category_model.dart';
import '../../models/game_type.dart';
import '../../services/audio_service.dart';
import '../painters/bg_painter.dart';
import '../painters/confetti_painter.dart';
import '../theme.dart';
import '../widgets/answer_slot_row.dart';
import '../widgets/emoji_card.dart';
import '../widgets/hud_bar.dart';
import '../widgets/letter_tile.dart';
import '../widgets/mascot_widget.dart';
import '../overlays/achievement_toast.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/success_overlay.dart';

/// Main gameplay screen.
/// BlocConsumer.listener drives animations and audio.
/// BlocConsumer.builder drives UI.
class GameScreen extends StatefulWidget {
  final AudioService audioService;

  const GameScreen({super.key, required this.audioService});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  // ── Animation controllers ─────────────────────────────────────────────────
  late final AnimationController _bg;
  late final AnimationController _confetti;
  late final AnimationController _shake;
  late final AnimationController _flash;

  late final Animation<double>  _confettiAnim;
  late final Animation<double>  _shakeDx;
  late final Animation<double>  _flashAlpha;

  // ── UI state ──────────────────────────────────────────────────────────────
  MascotMood      _mood           = MascotMood.idle;
  GamePlaying?    _cachedPlaying;   // last playing state for overlay display
  String?         _activeToast;
  Key             _toastKey        = UniqueKey();

  @override
  void initState() {
    super.initState();

    _bg = AnimationController(
      vsync:    this,
      duration: const Duration(seconds: 16),
    )..repeat();

    _confetti = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 2300),
    );
    _confettiAnim = CurvedAnimation(parent: _confetti, curve: Curves.easeOut);

    _shake = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 480),
    );
    _shakeDx = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0,   end: -14.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -14.0, end:  14.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  14.0, end: -14.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -14.0, end:  14.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  14.0, end:   0.0), weight: 1),
    ]).animate(_shake);

    _flash = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 360),
    );
    _flashAlpha = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.44), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.44, end: 0.0), weight: 3),
    ]).animate(_flash);
  }

  @override
  void dispose() {
    _bg.dispose();
    _confetti.dispose();
    _shake.dispose();
    _flash.dispose();
    super.dispose();
  }

  // ── Side-effect handler ────────────────────────────────────────────────────
  void _onStateChange(BuildContext ctx, GameState state) {
    switch (state) {
      case GamePlaying():
        setState(() {
          _mood = MascotMood.idle;
          // Reset confetti when new level starts (after success)
          _confetti.reset();
          _activeToast = null;
        });

      case GameCorrect():
        setState(() => _mood = MascotMood.happy);
        _confetti.forward(from: 0);
        widget.audioService.play(SoundEffect.correct);
        if (state.achievement != null) {
          setState(() {
            _activeToast = state.achievement;
            _toastKey    = UniqueKey();
          });
        }

      case GameWrong():
        setState(() => _mood = MascotMood.sad);
        _shake.forward(from: 0);
        _flash.forward(from: 0);
        widget.audioService.play(SoundEffect.wrong);

      case GameOver():
        setState(() => _mood = MascotMood.sad);
        widget.audioService.play(SoundEffect.gameOver);
        // Push session stats to AppCubit (stats recorded on explicit home/retry)

      default:
        break;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  CategoryModel _getMeta(String category) =>
      WordRepository().findByName(category) ?? WordRepository.categories.first;

  void _goHome(GameCubit cubit) {
    context.read<AppCubit>().returnHome(
      sessionScore:      cubit.sessionScore,
      sessionStars:      cubit.sessionStars,
      sessionBestStreak: cubit.sessionBestStreak,
      sessionWords:      cubit.sessionWords,
    );
    cubit.exitGame();
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<GameCubit, GameState>(
        listener: _onStateChange,
        builder:  (ctx, state) {
          if (state is GamePlaying) _cachedPlaying = state;
          final playing = state is GamePlaying ? state : _cachedPlaying;
          if (playing == null) return const SizedBox.shrink();

          final meta        = _getMeta(playing.category);
          final cubit       = ctx.read<GameCubit>();
          final interactive = state is GamePlaying;
          final size        = MediaQuery.of(ctx).size;

          return Scaffold(
            body: Stack(
              children: [
                // ── Animated background ──
                AnimatedBuilder(
                  animation: _bg,
                  builder: (ctx, _) => CustomPaint(
                    size: size,
                    painter: BgPainter(progress: _bg.value, accent: meta.accentColor),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin:  Alignment.topCenter,
                      end:    Alignment.bottomCenter,
                      colors: [
                        AppTheme.bg,
                        meta.accentColor.withValues(alpha: 0.07),
                        AppTheme.bg,
                      ],
                    ),
                  ),
                ),

                // ── Main game content ──
                SafeArea(
                  child: Column(
                    children: [
                      // HUD
                      HudBar(
                        state:     playing,
                        timerAnim: _bg, // unused anim, timer drawn from state
                        onHome:    () => _goHome(cubit),
                        onSpeak:   cubit.speakCurrentWord,
                      ),
                      const SizedBox(height: 6),

                      // Category badge
                      _CatBadge(meta: meta, level: playing.level + 1),
                      const SizedBox(height: 16),

                      // Emoji + info card + mascot
                      _heroRow(playing, meta),
                      const SizedBox(height: 20),

                      // Game-type specific content
                      AnimatedBuilder(
                        animation: _shake,
                        builder: (_, child) => Transform.translate(
                          offset: interactive
                              ? Offset.zero
                              : Offset(_shakeDx.value, 0),
                          child: child,
                        ),
                        child: _gameContent(playing, cubit, interactive),
                      ),

                      const Spacer(),
                    ],
                  ),
                ),

                // ── Red flash on wrong ──
                AnimatedBuilder(
                  animation: _flashAlpha,
                  builder: (ctx, _) => IgnorePointer(
                    child: Container(
                      color: Colors.red.withValues(alpha: _flashAlpha.value),
                    ),
                  ),
                ),

                // ── Confetti ──
                if (state is GameCorrect)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _confettiAnim,
                        builder: (ctx, _) => CustomPaint(
                          painter: ConfettiPainter(progress: _confettiAnim.value),
                        ),
                      ),
                    ),
                  ),

                // ── Success overlay ──
                if (state is GameCorrect)
                  SuccessOverlay(
                    state:   state,
                    catMeta: meta,
                    onNext:  () {
                      widget.audioService.play(SoundEffect.tap);
                      cubit.nextLevel();
                    },
                  ),

                // ── Achievement toast ──
                if (_activeToast != null)
                  Positioned(
                    top:   MediaQuery.of(ctx).padding.top + 68,
                    left:  20,
                    right: 20,
                    child: Center(
                      child: AchievementToast(
                        key:  _toastKey,
                        text: _activeToast!,
                      ),
                    ),
                  ),

                // ── Game over overlay ──
                if (state is GameOver)
                  GameOverOverlay(
                    state:   state,
                    onRetry: () {
                      context.read<AppCubit>().returnHome(
                        sessionScore:      state.sessionScore,
                        sessionStars:      state.sessionStars,
                        sessionBestStreak: state.sessionBestStreak,
                        sessionWords:      state.sessionWords,
                      );
                      cubit.retryGame();
                    },
                    onHome: () {
                      context.read<AppCubit>().returnHome(
                        sessionScore:      state.sessionScore,
                        sessionStars:      state.sessionStars,
                        sessionBestStreak: state.sessionBestStreak,
                        sessionWords:      state.sessionWords,
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Hero row ───────────────────────────────────────────────────────────────
  Widget _heroRow(GamePlaying s, CategoryModel meta) {
    return Row(
      mainAxisAlignment:  MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Info card (letter count + speak)
        _InfoCard(letterCount: s.word.word.length),
        const SizedBox(width: 14),
        // Emoji hero
        EmojiCard(emoji: s.word.emoji, accentColor: meta.accentColor),
        const SizedBox(width: 14),
        // Mascot
        MascotWidget(mood: _mood),
      ],
    );
  }

  // ── Game content switcher ──────────────────────────────────────────────────
  Widget _gameContent(GamePlaying s, GameCubit cubit, bool interactive) {
    return switch (s.gameType) {
      GameType.wordAssembly   => _wordAssemblyUI(s, cubit, interactive),
      GameType.missingLetter  => _missingLetterUI(s, cubit, interactive),
      GameType.soundToPicture => _soundToPictureUI(s, cubit, interactive),
    };
  }

  // ── Word assembly ──────────────────────────────────────────────────────────
  Widget _wordAssemblyUI(GamePlaying s, GameCubit cubit, bool interactive) {
    return Column(
      children: [
        // Answer slots
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: AnswerSlotRow(
            slots:       s.slots,
            onSlotTap:   interactive ? cubit.tapSlot : (i) {},
            interactive: interactive,
          ),
        ),
        const SizedBox(height: 12),
        // Hint button
        _HintButton(hintsLeft: s.hintsLeft, onTap: interactive ? cubit.useHint : null),
        const SizedBox(height: 14),
        // Letter pool
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            alignment:  WrapAlignment.center,
            spacing:    10,
            runSpacing: 10,
            children: List.generate(s.pool.length, (i) => LetterTile(
              letter: s.pool[i],
              color:  s.tileColors[i],
              used:   s.pool[i].isEmpty,
              onTap:  interactive ? () => cubit.tapTile(i) : null,
            )),
          ),
        ),
      ],
    );
  }

  // ── Missing letter ─────────────────────────────────────────────────────────
  Widget _missingLetterUI(GamePlaying s, GameCubit cubit, bool interactive) {
    final chars   = s.word.word.split('');
    final missing = s.missingLetterIndex;
    return Column(
      children: [
        // Partial word display
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Wrap(
            alignment:  WrapAlignment.center,
            spacing:    6,
            runSpacing: 6,
            children: List.generate(chars.length, (i) {
              final isBlank = i == missing;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 54, height: 54,
                decoration: BoxDecoration(
                  color: isBlank
                      ? (s.slots[0] != null ? AppTheme.surfHi : AppTheme.surf)
                      : AppTheme.surfHi,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isBlank
                        ? const Color(0xFFA78BFA)
                        : AppTheme.border.withValues(alpha: 0.3),
                    width: isBlank ? 2.2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    isBlank ? (s.slots[0] ?? '?') : chars[i],
                    style: TextStyle(
                      color:      isBlank && s.slots[0] == null
                          ? AppTheme.txtSecondary
                          : Colors.white,
                      fontSize:   22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        _HintButton(hintsLeft: s.hintsLeft, onTap: interactive ? cubit.useHint : null),
        const SizedBox(height: 14),
        // Letter pool
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            alignment:  WrapAlignment.center,
            spacing:    10,
            runSpacing: 10,
            children: List.generate(s.pool.length, (i) => LetterTile(
              letter: s.pool[i],
              color:  s.tileColors[i],
              used:   s.pool[i].isEmpty,
              onTap:  interactive ? () => cubit.tapTile(i) : null,
            )),
          ),
        ),
      ],
    );
  }

  // ── Sound to picture ───────────────────────────────────────────────────────
  Widget _soundToPictureUI(GamePlaying s, GameCubit cubit, bool interactive) {
    final choices = s.pictureChoices ?? [];
    return Column(
      children: [
        // Speak button
        GestureDetector(
          onTap: interactive ? cubit.speakCurrentWord : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color:      const Color(0xFF60A5FA).withValues(alpha: 0.5),
                  blurRadius: 16,
                )
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text('استمع للكلمة',
                  style: TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        // 2×2 emoji choice grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GridView.builder(
            shrinkWrap: true,
            physics:   const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount:   2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing:  12,
            ),
            itemCount:   choices.length,
            itemBuilder: (_, i) {
              final choice = choices[i];
              return GestureDetector(
                onTap: interactive ? () => cubit.tapPictureChoice(choice) : null,
                child: Container(
                  decoration: BoxDecoration(
                    color:        AppTheme.surf,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppTheme.border.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(choice.emoji, style: const TextStyle(fontSize: 46)),
                      const SizedBox(height: 4),
                      Text(choice.word,
                        style: const TextStyle(
                          color:      AppTheme.txtSecondary,
                          fontSize:   12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Small helpers ────────────────────────────────────────────────────────────

class _CatBadge extends StatelessWidget {
  final CategoryModel meta;
  final int           level;
  const _CatBadge({required this.meta, required this.level});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          gradient:     meta.gradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color:      meta.accentColor.withValues(alpha: 0.45),
              blurRadius: 16,
              offset:     const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(meta.emoji, style: const TextStyle(fontSize: 15)),
            const SizedBox(width: 6),
            Text(
              '${meta.name}  —  مستوى $level',
              style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final int letterCount;
  const _InfoCard({required this.letterCount});

  @override
  Widget build(BuildContext context) => Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: AppTheme.glass(radius: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔤', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              '$letterCount',
              style: const TextStyle(
                color: AppTheme.txtPrimary, fontSize: 22, fontWeight: FontWeight.bold,
              ),
            ),
            const Text('حروف',
              style: TextStyle(color: AppTheme.txtSecondary, fontSize: 10)),
          ],
        ),
      );
}

class _HintButton extends StatelessWidget {
  final int          hintsLeft;
  final VoidCallback? onTap;
  const _HintButton({required this.hintsLeft, this.onTap});

  @override
  Widget build(BuildContext context) {
    final has = hintsLeft > 0 && onTap != null;
    return GestureDetector(
      onTap: has ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
        decoration: BoxDecoration(
          color: has ? AppTheme.surfHi : AppTheme.surf.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: has
                ? const Color(0xFFFFD60A).withValues(alpha: 0.6)
                : AppTheme.border.withValues(alpha: 0.2),
          ),
          boxShadow: has
              ? [
                  BoxShadow(
                    color:      const Color(0xFFFFD60A).withValues(alpha: 0.18),
                    blurRadius: 12,
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💡', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Text(
              'مساعدة  ($hintsLeft متبقية)',
              style: TextStyle(
                color:      has ? const Color(0xFFFFD60A) : AppTheme.txtSecondary,
                fontSize:   14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
