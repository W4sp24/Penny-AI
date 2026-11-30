import 'package:flutter/material.dart';

import '../../../core/feedback/feels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../shared-screen-components/shared_components.dart';

/// The category picker: four tiles per row, green outline on the picked one.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 3 * _gap) / 4 - 0.01;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final c in categories)
              SizedBox(
                width: width,
                child: _Tile(
                  category: c,
                  selected: c.id == selectedId,
                  onTap: () {
                    Feels.tap();
                    onSelected(c.id);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.small);
    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          // In front, so the thicker outline doesn't resize the tile.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.meterOk : const Color(0x14101828),
              width: selected ? 2 : 0.5,
            ),
          ),
          child: Column(
            children: [
              // Pops when it becomes the selected one.
              TweenAnimationBuilder<double>(
                key: ValueKey(selected),
                tween: Tween(begin: selected ? 0.8 : 1, end: 1),
                duration: duration,
                curve: AppMotion.pop,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: IconTile.category(category, size: 44),
              ),
              const SizedBox(height: 6),
              Text(
                // "Load/Internet" is too long for a tile.
                category.name.split('/').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.caption1.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.greenSoftText : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
