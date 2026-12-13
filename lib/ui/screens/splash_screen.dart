import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';

/// Animated splash shown at app launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _scale, _fade;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 1050));
    _scale = Tween<double>(begin: 0.35, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌟', style: TextStyle(fontSize: 110)),
                  const SizedBox(height: 18),
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [Color(0xFFA78BFA), Color(0xFF60A5FA), Color(0xFF34D399)],
                    ).createShader(b),
                    child: const Text(
                      'لعبة الكلمات',
                      style: TextStyle(
                        color: Colors.white, fontSize: 46, fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('تعلّم العربية باللعب! 🎮',
                    style: TextStyle(color: AppTheme.txtSecondary, fontSize: 17)),
                  const SizedBox(height: 44),
                  const _BouncingDots(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BouncingDots extends StatefulWidget {
  const _BouncingDots();
  @override State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a;

  @override
  void initState() {
    super.initState();
    _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))
      ..repeat();
  }

  @override void dispose() { _a.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (ctx, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final t = ((_a.value - i * 0.16) % 1.0 + 1.0) % 1.0;
          return Transform.translate(
            offset: Offset(0, -sin(t * pi) * 11),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Container(
                width: 11, height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.tiles[i * 3],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
