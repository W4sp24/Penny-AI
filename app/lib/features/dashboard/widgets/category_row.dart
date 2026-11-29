import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../shared-screen-components/shared_components.dart';

/// One line of "Where it went" (v4 "CategoryRow", without a limit):
/// the category, what was spent, its share of the month and a thin bar.
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.category,
    required this.name,
    required this.minor,
    required this.share,
    this.showSeparator = false,
  });

  /// Null when the transaction's category was deleted.
  final Category? category;
  final String name;
  final int minor;

  /// 0 to 1: this category's part of all spending in the month.
  final double share;
  final bool showSeparator;

  @override
  Widget build(BuildContext context) {
    final color = category == null
        ? AppColors.inkSecondary
        : CategoryStyle.colorOf(category!);
    final percent = (share * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: showSeparator
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.hairline)),
            )
          : null,
      child: Row(
        children: [
          category == null
              ? const IconTile(icon: Icons.category_rounded, color: AppColors.inkSecondary)
              : IconTile.category(category!),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(name,
                          style: AppText.headline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      Money(minor, AppConfig.baseCurrency).toString(),
                      style: AppText.headline.copyWith(fontFeatures: AppText.tabular),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: share.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.fill,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$percent%',
                        textAlign: TextAlign.right,
                        style: AppText.footnote.copyWith(color: AppColors.inkSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
