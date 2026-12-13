import 'package:flutter/material.dart';
import '../theme.dart';

/// A single draggable/tappable letter tile in the pool.
class LetterTile extends StatefulWidget {
  final String  letter;
  final Color   color;
  final bool    used;        // greyed out but keeps its space
  final VoidCallback? onTap;

  const LetterTile({
    super.key,
    required this.letter,
    required this.color,
    required this.used,
    this.onTap,
  });

  @override State<LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<LetterTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 90),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.82).animate(_press);
  }

  @override void dispose() { _press.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) { if (!widget.used) _press.forward(); },
      onTapUp:     (_) { _press.reverse(); widget.onTap?.call(); },
      onTapCancel: ()  => _press.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 58, height: 58,
          decoration: widget.used
              ? BoxDecoration(
                  color:        AppTheme.surf.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(16),
                  border:       Border.all(
                    color: AppTheme.border.withValues(alpha: 0.12),
                  ),
                )
              : BoxDecoration(
                  color:        widget.color,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color:      widget.color.withValues(alpha: 0.70),
                      blurRadius: 14,
                      offset:     const Offset(0, 4),
                    ),
                    BoxShadow(
                      color:      widget.color.withValues(alpha: 0.30),
                      blurRadius: 26,
                      spreadRadius: 1,
                    ),
                  ],
                ),
          child: Center(
            child: Text(
              widget.used ? '' : widget.letter,
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   26,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.black38, blurRadius: 6)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
