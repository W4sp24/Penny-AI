import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/category.dart';

/// Turns the strings stored on a Category into things Flutter can draw.
/// Category.icon holds a Material icon name ("restaurant") and
/// Category.color holds a hex string ("#00C27A").
class CategoryStyle {
  CategoryStyle._();

  /// Every icon name used in default_categories.dart.
  static const _icons = <String, IconData>{
    'restaurant': Icons.restaurant_rounded,
    'directions_bus': Icons.directions_bus_rounded,
    'wifi': Icons.wifi_rounded,
    'school': Icons.school_rounded,
    'receipt_long': Icons.receipt_long_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'favorite': Icons.favorite_rounded,
    'more_horiz': Icons.more_horiz_rounded,
    'payments': Icons.payments_rounded,
    'account_balance_wallet': Icons.account_balance_wallet_rounded,
    'add_circle': Icons.add_circle_rounded,
  };

  /// The icon for a name, or a plain "category" icon for unknown names.
  static IconData icon(String name) => _icons[name] ?? Icons.category_rounded;

  /// "#00C27A" or "00C27A" -> Color. Falls back to grey if it can't parse.
  static Color color(String hex) {
    final digits = hex.replaceFirst('#', '');
    final value = int.tryParse(digits, radix: 16);
    if (value == null || digits.length != 6) return AppColors.inkSecondary;
    return Color(0xFF000000 | value);
  }

  /// The pale background behind a category icon (the color at 14% on white).
  static Color tint(Color color) =>
      Color.alphaBlend(color.withValues(alpha: 0.14), Colors.white);

  /// Shortcuts that read straight from a Category.
  static IconData iconOf(Category c) => icon(c.icon);
  static Color colorOf(Category c) => color(c.color);
}
