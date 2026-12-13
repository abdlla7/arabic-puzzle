import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/app/app_cubit.dart';
import '../../data/word_repository.dart';
import '../../models/category_model.dart';
import '../../models/game_type.dart';
import '../../models/player_stats.dart';
import '../painters/bg_painter.dart';
import '../theme.dart';
import '../widgets/category_card.dart';

/// Category selection home screen.
class HomeScreen extends StatefulWidget {
  final PlayerStats stats;

  const HomeScreen({super.key, required this.stats});

  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _bg;
  late final AnimationController _hero;
  late final Animation<double>   _heroScale;

  // All game types available per category
  static const _gameTypes = GameType.values;

  @override
  void initState() {
    super.initState();
    _bg   = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
    _hero = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _heroScale = Tween<double>(begin: 0.65, end: 1.0)
        .animate(CurvedAnimation(parent: _hero, curve: Curves.elasticOut));
    _hero.forward();
  }

  @override
  void dispose() { _bg.dispose(); _hero.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            AnimatedBuilder(
              animation: _bg,
              builder: (ctx, _) => CustomPaint(
                size: size,
                painter: BgPainter(progress: _bg.value),
              ),
            ),
            Container(decoration: const BoxDecoration(gradient: AppTheme.bgGradient)),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  ScaleTransition(scale: _heroScale, child: _heroSection()),
                  const SizedBox(height: 14),
                  _statsRow(),
                  const SizedBox(height: 18),
                  Expanded(child: _categoryGrid()),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroSection() => Column(
        children: [
          const Text('🌟', style: TextStyle(fontSize: 68)),
          const SizedBox(height: 6),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [Color(0xFFA78BFA), Color(0xFF60A5FA)],
            ).createShader(b),
            child: const Text(
              'لعبة الكلمات',
              style: TextStyle(
                color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          const Text('اختر فئة للبدء 👇',
            style: TextStyle(color: AppTheme.txtSecondary, fontSize: 14)),
        ],
      );

  Widget _statsRow() {
    final s = widget.stats;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          _StatBox('⭐', '${s.totalStars}',    'نجوم'),
          const SizedBox(width: 8),
          _StatBox('🔥', '${s.bestStreak}',   'سلسلة'),
          const SizedBox(width: 8),
          _StatBox('🏆', '${s.totalScore}',   'نقاط'),
          const SizedBox(width: 8),
          _StatBox('✅', '${s.wordsCompleted}', 'كلمات'),
        ],
      ),
    );
  }

  Widget _categoryGrid() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: GridView.builder(
          physics:         const NeverScrollableScrollPhysics(),
          gridDelegate:    const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:    2,
            childAspectRatio:  1.35,
            crossAxisSpacing:  12,
            mainAxisSpacing:   12,
          ),
          itemCount:  WordRepository.categories.length,
          itemBuilder: (_, i) {
            final cat      = WordRepository.categories[i];
            final unlocked = cat.isUnlocked(widget.stats.totalScore);
            return CategoryCard(
              meta:           cat,
              unlocked:       unlocked,
              availableTypes: _gameTypes,
              onTap:          _startGame,
            );
          },
        ),
      );

  void _startGame(CategoryModel cat, GameType type) {
    context.read<AppCubit>().playCategory(
      category: cat.name,
      gameType:  type,
    );
  }
}

class _StatBox extends StatelessWidget {
  final String icon, value, label;
  const _StatBox(this.icon, this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: AppTheme.glass(radius: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 2),
              Text(value,
                style: const TextStyle(
                  color: AppTheme.txtPrimary, fontSize: 16, fontWeight: FontWeight.bold,
                ),
              ),
              Text(label,
                style: const TextStyle(color: AppTheme.txtSecondary, fontSize: 10)),
            ],
          ),
        ),
      );
}
