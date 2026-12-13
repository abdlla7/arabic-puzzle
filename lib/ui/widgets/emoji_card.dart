import 'package:flutter/material.dart';
import '../theme.dart';

/// Bobbing emoji card — the central game hero display.
class EmojiCard extends StatefulWidget {
  final String emoji;
  final Color  accentColor;

  const EmojiCard({super.key, required this.emoji, required this.accentColor});

  @override State<EmojiCard> createState() => _EmojiCardState();
}

class _EmojiCardState extends State<EmojiCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;
  late final Animation<double>   _offset;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
    _offset = Tween<double>(begin: -7, end: 7)
        .animate(CurvedAnimation(parent: _bob, curve: Curves.easeInOut));
  }

  @override void dispose() { _bob.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (ctx, _) => Transform.translate(
        offset: Offset(0, _offset.value * 0.48),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          width: 148, height: 148,
          decoration: BoxDecoration(
            color:        AppTheme.surf,
            borderRadius: BorderRadius.circular(36),
            border:       Border.all(
              color: widget.accentColor.withValues(alpha: 0.55),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color:        widget.accentColor.withValues(alpha: 0.35),
                blurRadius:   30,
                spreadRadius: 2,
              ),
              BoxShadow(
                color:      Colors.black.withValues(alpha: 0.3),
                blurRadius: 18,
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Text(
                widget.emoji,
                key:   ValueKey(widget.emoji),
                style: const TextStyle(fontSize: 82),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
