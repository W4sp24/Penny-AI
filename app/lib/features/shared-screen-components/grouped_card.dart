import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The white rounded card that groups rows (lists on Budget and History).
/// Children are clipped to the rounded corners.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// One row of a [GroupedCard]: an icon tile, then [child]. The line under
/// the row starts after the icon, like an iOS list.
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.leading,
    required this.child,
    this.showSeparator = false,
  });

  final Widget leading;
  final Widget child;
  final bool showSeparator; // not on the last row

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
              decoration: showSeparator
                  ? const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.rowLine,
                          width: 0.5,
                        ),
                      ),
                    )
                  : null,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
