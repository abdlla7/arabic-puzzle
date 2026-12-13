import 'package:flutter/material.dart';
import '../theme.dart';
import '../../cubits/game/game_state.dart';

/// Top HUD: home, hearts, countdown ring, streak badge, score.
class HudBar extends StatelessWidget {
  final GamePlaying state;
  final Animation<double> timerAnim; // same AnimationController as game screen
  final VoidCallback onHome;
  final VoidCallback onSpeak;

  const HudBar({
    super.key,
    required this.state,
    required this.timerAnim,
    required this.onHome,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        children: [
          // Home button
          _IconBtn(icon: Icons.home_rounded, onTap: onHome),
          const SizedBox(width: 8),
          // Hearts
          ...List.generate(GameConstants.maxLives, (i) {
            final alive = i < state.lives;
            return Padding(
              padding: const EdgeInsets.only(left: 3),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Text(
                  alive ? '❤️' : '🖤',
                  key: ValueKey('h${i}_$alive'),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            );
          }),
          const Spacer(),
          // Timer ring
          _TimerRing(pct: state.timerPct, secs: state.secondsLeft),
          const Spacer(),
          // Streak badge
          if (state.streak >= 2) ...[
            _StreakBadge(streak: state.streak, label: state.streakLabel),
            const SizedBox(width: 6),
          ],
          // Speak button
          _IconBtn(icon: Icons.volume_up_rounded, onTap: onSpeak),
          const SizedBox(width: 6),
          // Score
          _ScoreChip(score: state.score),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40, height: 40,
          decoration: AppTheme.glass(radius: 12),
          child: Icon(icon, color: AppTheme.txtSecondary, size: 20),
        ),
      );
}

class _TimerRing extends StatelessWidget {
  final double pct;
  final int    secs;
  const _TimerRing({required this.pct, required this.secs});

  @override
  Widget build(BuildContext context) {
    final col = pct > 0.55
        ? const Color(0xFF34D399)
        : pct > 0.3
            ? const Color(0xFFFFD60A)
            : const Color(0xFFFF6B6B);
    return SizedBox(
      width: 52, height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48, height: 48,
            child: CircularProgressIndicator(
              value:            pct,
              strokeWidth:      5,
              strokeCap:        StrokeCap.round,
              backgroundColor: AppTheme.border.withValues(alpha: 0.3),
              valueColor:       AlwaysStoppedAnimation(col),
            ),
          ),
          Text(
            '$secs',
            style: TextStyle(
              color:      col,
              fontSize:   13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatefulWidget {
  final int    streak;
  final String label;
  const _StreakBadge({required this.streak, required this.label});
  @override State<_StreakBadge> createState() => _StreakBadgeState();
}

class _StreakBadgeState extends State<_StreakBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double>   _sc;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 750),
    )..repeat(reverse: true);
    _sc = Tween<double>(begin: 0.91, end: 1.10)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: _sc,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF3300)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color:      const Color(0xFFFF5500).withValues(alpha: 0.55),
                blurRadius: 12,
              )
            ],
          ),
          child: Text(
            '🔥 ×${widget.streak} ${widget.label}',
            style: const TextStyle(
              color:      Colors.white,
              fontSize:   12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
}

class _ScoreChip extends StatelessWidget {
  final int score;
  const _ScoreChip({required this.score});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: AppTheme.glass(radius: 14),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.6),
                end:   Offset.zero,
              ).animate(a),
              child: c,
            ),
          ),
          child: Text(
            '⭐ $score',
            key: ValueKey(score),
            style: const TextStyle(
              color:      Color(0xFFA78BFA),
              fontSize:   15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
}
