import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/category.dart';
import 'icon_tile.dart';

/// The v4 pill chip. Used as a category picker (form, Review) and as a
/// filter (History). Selected chips turn soft green with a check mark.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tile,
  });

  /// A chip with the category's colored icon tile.
  factory CategoryChip.category(
    Category category, {
    Key? key,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return CategoryChip(
      key: key,
      label: category.name,
      selected: selected,
      onTap: onTap,
      tile: IconTile.category(category, size: 28),
    );
  }

  final String label;
  final bool selected;
  final VoidCallback? onTap; // null = disabled
  final Widget? tile; // e.g. IconTile; leave null for "All"

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final Color background;
    final Color foreground;
    final BorderSide border;
    if (disabled) {
      background = AppColors.fill;
      foreground = AppColors.inkTertiary;
      border = BorderSide.none;
    } else if (selected) {
      background = AppColors.greenSoft;
      foreground = AppColors.greenSoftText;
      border = const BorderSide(color: AppColors.meterOk, width: 2);
    } else {
      background = AppColors.surface;
      foreground = AppColors.ink;
      border = const BorderSide(color: AppColors.hairline);
    }

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: background,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            height: AppSpacing.minTap,
            padding: EdgeInsets.only(left: tile == null ? 16 : 8, right: 14),
            decoration: ShapeDecoration(
              shape: StadiumBorder(side: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tile != null) ...[tile!, const SizedBox(width: AppSpacing.sm)],
                Text(
                  label,
                  style: AppText.subheadline.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.check_rounded, size: 16, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
