import 'package:flutter/material.dart';
import '../theme.dart';

/// Row of answer slots the player fills by tapping tiles.
/// Tapping a filled slot returns the letter to the pool.
class AnswerSlotRow extends StatelessWidget {
  final List<String?> slots;
  final void Function(int) onSlotTap;
  final bool interactive;

  const AnswerSlotRow({
    super.key,
    required this.slots,
    required this.onSlotTap,
    this.interactive = true,
  });

  double _slotSize() {
    final n = slots.length;
    if (n <= 3) return 66;
    if (n <= 5) return 58;
    if (n <= 7) return 52;
    return 46;
  }

  @override
  Widget build(BuildContext context) {
    final sz = _slotSize();
    return Wrap(
      alignment:  WrapAlignment.center,
      spacing:    8,
      runSpacing: 8,
      children: List.generate(slots.length, (i) {
        final letter = slots[i];
        return GestureDetector(
          onTap: interactive && letter != null ? () => onSlotTap(i) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width:  sz,
            height: sz,
            decoration: BoxDecoration(
              color:        letter != null ? AppTheme.surfHi : AppTheme.surf,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: letter != null
                    ? const Color(0xFFA78BFA)
                    : AppTheme.border.withValues(alpha: 0.45),
                width: letter != null ? 2.2 : 1.5,
              ),
              boxShadow: letter != null
                  ? [
                      BoxShadow(
                        color:      const Color(0xFFA78BFA).withValues(alpha: 0.38),
                        blurRadius: 10,
                      )
                    ]
                  : [],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 190),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  letter ?? '',
                  key: ValueKey(letter),
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
