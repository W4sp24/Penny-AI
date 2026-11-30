import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/category.dart';
import 'category_style.dart';
import 'penny_icon.dart';

/// The small rounded square with an icon in it.
/// Used inside rows, chips, banners and empty states.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required IconData this.icon,
    required this.color,
    this.background,
    this.size = 40,
  });

  /// A tile in a category's own color, e.g. green fork and knife for Food.
  factory IconTile.category(Category category, {Key? key, double size = 40}) {
    final color = CategoryStyle.colorOf(category);
    return IconTile(
      key: key,
      icon: CategoryStyle.iconOf(category),
      color: color,
      background: CategoryStyle.tint(color),
      size: size,
    );
  }

  /// The violet Penny tile with the chat-peso mark.
  const IconTile.penny({super.key, this.size = 28})
    : icon = null,
      color = Colors.white,
      background = AppColors.penny;

  final IconData? icon; // null = Penny's mark
  final Color color;
  final Color? background; // defaults to a pale tint of [color]
  final double size;

  @override
  Widget build(BuildContext context) {
    final penny = icon == null;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: penny ? null : background ?? CategoryStyle.tint(color),
        gradient: penny ? AppColors.pennyGradient : null,
        borderRadius: BorderRadius.circular(size * (penny ? 0.31 : 0.28)),
      ),
      child: penny
          ? PennyMark(size: size * 0.62, color: color)
          : Icon(icon, color: color, size: size * 0.55),
    );
  }
}
