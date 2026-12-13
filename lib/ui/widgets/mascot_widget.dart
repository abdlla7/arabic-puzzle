import 'package:flutter/material.dart';
import '../theme.dart';

enum MascotMood { idle, happy, sad }

/// Animated mascot that reacts to game events.
class MascotWidget extends StatelessWidget {
  final MascotMood mood;

  const MascotWidget({super.key, required this.mood});

  String get _emoji => switch (mood) {
        MascotMood.happy => '🤩',
        MascotMood.sad   => '😟',
        MascotMood.idle  => '😊',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72, height: 72,
      decoration: BoxDecoration(
        color:  AppTheme.surf,
        shape:  BoxShape.circle,
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.3),
            blurRadius: 14,
          )
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Text(
            _emoji,
            key:   ValueKey(mood),
            style: const TextStyle(fontSize: 38),
          ),
        ),
      ),
    );
  }
}
