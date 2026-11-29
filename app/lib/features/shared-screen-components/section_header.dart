import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

/// A section title with an optional green text link on the right,
/// e.g. "Today ........ See all".
///
/// [small] gives the 15pt day header used in History ("Today, Nov 18"),
/// with [trailingText] for the day's total.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailingText,
    this.small = false,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailingText;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final titleStyle = small
        ? AppText.subheadline.copyWith(fontWeight: FontWeight.w600)
        : AppText.title3;
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Text(title, style: titleStyle)),
          if (trailingText != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Text(
                trailingText!,
                style: AppText.subheadline.copyWith(
                  color: AppColors.inkSecondary,
                  fontFeatures: AppText.tabular,
                ),
              ),
            ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.link,
                minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
                textStyle:
                    AppText.subheadline.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
