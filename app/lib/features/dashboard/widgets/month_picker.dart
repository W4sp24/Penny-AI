import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';

/// "<  November 2026  >" (v4 "MonthPicker"). The next arrow is greyed out
/// on the current month, since the future has no transactions.
class MonthPicker extends StatelessWidget {
  const MonthPicker({super.key, required this.month, required this.onChanged});

  /// Any day of the month being shown.
  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final canGoNext = month.isBefore(DateTime(now.year, now.month));
    return Container(
      height: AppSpacing.minTap,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous month',
            color: AppColors.link,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
          ),
          Expanded(
            child: Text(
              DateFormat('MMMM y').format(month),
              textAlign: TextAlign.center,
              style: AppText.headline,
            ),
          ),
          IconButton(
            tooltip: 'Next month',
            color: AppColors.link,
            disabledColor: AppColors.separator,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: canGoNext
                ? () => onChanged(DateTime(month.year, month.month + 1))
                : null,
          ),
        ],
      ),
    );
  }
}
