import 'package:flutter/material.dart';
import '../../cubits/game/game_state.dart';
import '../../models/category_model.dart';
import '../theme.dart';

/// Full-screen win overlay shown after a correct answer.
class SuccessOverlay extends StatefulWidget {
  final GameCorrect    state;
  final CategoryModel  catMeta;
  final VoidCallback   onNext;

  const SuccessOverlay({
    super.key,
    required this.state,
    required this.catMeta,
    required this.onNext,
  });

  @override State<SuccessOverlay> createState() => _SuccessOverlayState();
}

class _SuccessOverlayState extends State<SuccessOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop;
  late final Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _pop   = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _scale = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _pop, curve: Curves.elasticOut));
    _pop.forward();
  }

  @override void dispose() { _pop.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s    = widget.state;
    final meta = widget.catMeta;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.65),
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin:  const EdgeInsets.symmetric(horizontal: 26),
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppTheme.surf, AppTheme.surfHi],
                ),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: AppTheme.success, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color:        AppTheme.success.withValues(alpha: 0.38),
                    blurRadius:   44,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.word.emoji, style: const TextStyle(fontSize: 56)),
                  const SizedBox(height: 4),
                  const Text('أحسنت!',
                    style: TextStyle(
                      color: AppTheme.success, fontSize: 30, fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(s.word.word,
                    style: const TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Stars
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Icon(
                        i < s.starsEarned
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppTheme.gold, size: 38,
                      ),
                    )),
                  ),
                  const SizedBox(height: 12),
                  // Points badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color:        meta.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: meta.accentColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '+${s.pointsGained} نقطة',
                      style: TextStyle(
                        color:      meta.accentColor,
                        fontSize:   20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Next button
                  GestureDetector(
                    onTap: widget.onNext,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      decoration: BoxDecoration(
                        gradient:     meta.gradient,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color:      meta.accentColor.withValues(alpha: 0.55),
                            blurRadius: 18,
                          )
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('التالي',
                            style: TextStyle(
                              color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
