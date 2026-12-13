import 'package:flutter/material.dart';
import '../../data/word_repository.dart';
import '../../models/category_model.dart';
import '../../models/game_type.dart';
import '../theme.dart';

/// Home-screen category card with press animation & lock overlay.
class CategoryCard extends StatefulWidget {
  final CategoryModel meta;
  final bool          unlocked;
  final List<GameType> availableTypes;
  final void Function(CategoryModel, GameType) onTap;

  const CategoryCard({
    super.key,
    required this.meta,
    required this.unlocked,
    required this.availableTypes,
    required this.onTap,
  });

  @override State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double>   _sc;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 100),
    );
    _sc = Tween<double>(begin: 1.0, end: 0.93).animate(_press);
  }

  @override void dispose() { _press.dispose(); super.dispose(); }

  void _handleTap() {
    if (!widget.unlocked) return;
    if (widget.availableTypes.length == 1) {
      widget.onTap(widget.meta, widget.availableTypes.first);
      return;
    }
    _showGameTypeSheet();
  }

  void _showGameTypeSheet() {
    showModalBottomSheet<void>(
      context:         context,
      backgroundColor: AppTheme.surf,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color:        AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'اختر نوع اللعبة',
                style: const TextStyle(
                  color:      AppTheme.txtPrimary,
                  fontSize:   18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              ...widget.availableTypes.map(
                (t) => ListTile(
                  leading:  Text(t.icon, style: const TextStyle(fontSize: 26)),
                  title:    Text(t.displayName,
                    style: const TextStyle(color: AppTheme.txtPrimary, fontSize: 15)),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onTap(widget.meta, t);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) { if (widget.unlocked) _press.forward(); },
      onTapUp:     (_) { _press.reverse(); _handleTap(); },
      onTapCancel: ()  => _press.reverse(),
      child: ScaleTransition(
        scale: _sc,
        child: Container(
          decoration: BoxDecoration(
            gradient: widget.unlocked
                ? widget.meta.gradient
                : const LinearGradient(colors: [AppTheme.surf, AppTheme.surfHi]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.unlocked
                  ? widget.meta.accentColor.withValues(alpha: 0.45)
                  : AppTheme.border.withValues(alpha: 0.25),
            ),
            boxShadow: widget.unlocked
                ? [
                    BoxShadow(
                      color:      widget.meta.accentColor.withValues(alpha: 0.32),
                      blurRadius: 16,
                      offset:     const Offset(0, 5),
                    )
                  ]
                : [],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.unlocked ? widget.meta.emoji : '🔒',
                  style: TextStyle(
                    fontSize: widget.unlocked ? 36 : 28,
                  ),
                ),
                const Spacer(),
                Text(
                  widget.meta.name,
                  style: TextStyle(
                    color:      widget.unlocked ? Colors.white : AppTheme.txtSecondary,
                    fontSize:   17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                if (!widget.unlocked)
                  Text(
                    'افتح عند ${widget.meta.unlockScore} نقطة',
                    style: const TextStyle(color: AppTheme.txtSecondary, fontSize: 10),
                  )
                else
                  Text(
                    '${WordRepository.allWords.where((w) => w.category == widget.meta.name).length} كلمة',
                    style: const TextStyle(
                      color:   Colors.white70,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
