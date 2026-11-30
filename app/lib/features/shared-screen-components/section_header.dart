import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A section title with an optional green text link on the right,
/// e.g. "Recent ........ See all".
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
        ? AppText.subheadline.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.inkSecondary,
          )
        : AppText.title2;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: titleStyle),
            ),
          ),
          if (trailingText != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                trailingText!,
                style: AppText.footnote.copyWith(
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
                padding: const EdgeInsets.symmetric(horizontal: 6),
                textStyle: AppText.subheadline.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
