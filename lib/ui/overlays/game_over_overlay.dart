import 'package:flutter/material.dart';
import '../../cubits/game/game_state.dart';
import '../theme.dart';

/// Full-screen overlay when all lives are lost.
class GameOverOverlay extends StatelessWidget {
  final GameOver   state;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const GameOverOverlay({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.88),
        child: Center(
          child: Container(
            margin:  const EdgeInsets.symmetric(horizontal: 26),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end:   Alignment.bottomRight,
                colors: [Color(0xFF1C0A30), Color(0xFF16103A)],
              ),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: AppTheme.heart.withValues(alpha: 0.45),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color:      AppTheme.heart.withValues(alpha: 0.28),
                  blurRadius: 44,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('😔', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 10),
                const Text('انتهت الجولة',
                  style: TextStyle(
                    color: AppTheme.heart, fontSize: 28, fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _Row('⭐', 'النقاط',      '${s.sessionScore}'),
                const SizedBox(height: 8),
                _Row('🔥', 'أفضل سلسلة', '${s.sessionBestStreak}'),
                const SizedBox(height: 8),
                _Row('✅', 'الكلمات',     '${s.sessionWords}'),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: _Btn(
                        label:  'حاول مجدداً',
                        colors: const [Color(0xFF34D399), Color(0xFF059669)],
                        onTap:  onRetry,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Btn(
                        label:  'القائمة',
                        colors: const [AppTheme.surf, AppTheme.surfHi],
                        onTap:  onHome,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String icon, label, value;
  const _Row(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Text(label,
            style: const TextStyle(color: AppTheme.txtSecondary, fontSize: 14)),
          const Spacer(),
          Text(value,
            style: const TextStyle(
              color: AppTheme.txtPrimary, fontSize: 18, fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
}

class _Btn extends StatelessWidget {
  final String     label;
  final List<Color> colors;
  final VoidCallback onTap;
  const _Btn({required this.label, required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient:     LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(label,
              style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14,
              ),
            ),
          ),
        ),
      );
}
