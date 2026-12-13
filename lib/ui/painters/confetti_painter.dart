import 'dart:math';
import 'package:flutter/material.dart';

/// Full-screen confetti rain for win celebrations.
class ConfettiPainter extends CustomPainter {
  final double progress; // 0→1 over animation duration

  const ConfettiPainter({required this.progress});

  static final _rng      = Random(42);
  static final _particles = List.generate(92, (_) => _Particle(_rng));

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    for (final p in _particles) {
      final x = p.x * size.width + sin(progress * p.wobble * pi * 2) * 28;
      final y = p.startY * size.height + progress * p.speed * size.height;
      if (y > size.height + 30 || y < -30) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: fade * p.alpha)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.rotation);

      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.width / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.progress != progress;
}

class _Particle {
  final double x, startY, speed, rotation, alpha, width, height, wobble;
  final Color  color;
  final bool   isCircle;

  static const _palette = [
    Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D),
    Color(0xFFA78BFA), Color(0xFF34D399), Color(0xFFFF9A5C),
    Color(0xFF60A5FA), Color(0xFFF472B6), Color(0xFFFBBF24),
  ];

  _Particle(Random r)
      : x        = r.nextDouble(),
        startY   = -r.nextDouble() * 0.95,
        speed    = 0.22 + r.nextDouble() * 0.9,
        rotation = r.nextDouble() * pi * 8,
        alpha    = 0.6 + r.nextDouble() * 0.4,
        width    = 5  + r.nextDouble() * 11,
        height   = 7  + r.nextDouble() * 14,
        wobble   = 0.4 + r.nextDouble() * 2.2,
        color    = _palette[r.nextInt(_palette.length)],
        isCircle = r.nextBool();
}
