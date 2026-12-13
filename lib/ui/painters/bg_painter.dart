import 'dart:math';
import 'package:flutter/material.dart';

/// Floating Arabic letters background — rendered behind every screen.
class BgPainter extends CustomPainter {
  final double progress;
  final Color  accent;

  const BgPainter({required this.progress, this.accent = const Color(0xFFA78BFA)});

  static const _chars = [
    'أ','ب','ت','ث','ج','ح','خ','د','ذ','ر',
    'ز','س','ش','ص','ض','ط','ع','غ','ف','ق',
    'ك','ل',
  ];

  static final _rng   = Random(77);
  static final _items = List.generate(
    _chars.length,
    (i) => _Item(_rng, i, _chars[i]),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(textDirection: TextDirection.rtl);
    for (final it in _items) {
      final phase   = (progress * it.speed + it.phase) % 1.0;
      final y       = size.height * (1.0 - phase) + 20;
      final opacity = (sin(phase * pi) * 0.13 * it.opacity).clamp(0.0, 0.16);
      tp.text = TextSpan(
        text:  it.char,
        style: TextStyle(
          color:      accent.withValues(alpha: opacity),
          fontSize:   it.size,
          fontWeight: FontWeight.bold,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(it.x * size.width, y));
    }
  }

  @override
  bool shouldRepaint(BgPainter old) =>
      old.progress != progress || old.accent != accent;
}

class _Item {
  final double x, phase, size, opacity, speed;
  final String char;
  _Item(Random r, int i, String c)
      : char    = c,
        x       = r.nextDouble(),
        phase   = r.nextDouble(),
        size    = 14 + r.nextDouble() * 28,
        opacity = 0.4 + r.nextDouble() * 0.6,
        speed   = 0.5 + r.nextDouble() * 1.4;
}
