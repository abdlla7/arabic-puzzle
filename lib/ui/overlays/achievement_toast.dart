import 'package:flutter/material.dart';

/// Slide-in achievement toast that auto-dismisses.
class AchievementToast extends StatefulWidget {
  final String text;

  const AchievementToast({super.key, required this.text});

  @override State<AchievementToast> createState() => _AchievementToastState();
}

class _AchievementToastState extends State<AchievementToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _slide = Tween<Offset>(begin: const Offset(0, -2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _ctrl.reverse();
    });
  }

  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD60A), Color(0xFFF59E0B)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color:      const Color(0xFFFFD60A).withValues(alpha: 0.55),
              blurRadius: 22,
            )
          ],
        ),
        child: Text(
          widget.text,
          style: const TextStyle(
            color:      Colors.black87,
            fontSize:   15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
