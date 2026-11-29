import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/category.dart';
import 'category_style.dart';

/// The small rounded square with an icon in it (v4 "IconTile").
/// Used inside rows, chips, banners and empty states.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.background,
    this.size = 36,
  });

  /// A tile in a category's own color, e.g. green fork and knife for Food.
  factory IconTile.category(Category category, {Key? key, double size = 36}) {
    final color = CategoryStyle.colorOf(category);
    return IconTile(
      key: key,
      icon: CategoryStyle.iconOf(category),
      color: color,
      background: CategoryStyle.tint(color),
      size: size,
    );
  }

  /// The violet Penny tile with a white sparkle.
  const IconTile.penny({super.key, this.size = 28})
      : icon = Icons.auto_awesome_rounded,
        color = Colors.white,
        background = AppColors.penny;

  final IconData icon;
  final Color color;
  final Color? background; // defaults to a pale tint of [color]
  final double size;

  @override
  Widget build(BuildContext context) {
    // v4: 8 radius for small tiles, 16 for big ones, 12 in between.
    final radius = size <= 28
        ? AppRadius.small
        : size >= 64
            ? AppRadius.card
            : AppRadius.medium;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? CategoryStyle.tint(color),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}
