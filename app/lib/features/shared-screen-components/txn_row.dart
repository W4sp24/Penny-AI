import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

/// One transaction in a list (v4 "TxnRow"): icon tile, store name, a grey
/// meta line ("Food · Receipt saved") and the amount on the right.
///
/// Give it [onDelete] to allow swipe-left-to-delete (History). [dismissId]
/// must then be unique, e.g. the transaction id.
class TxnRow extends StatelessWidget {
  const TxnRow({
    super.key,
    required this.leading,
    required this.title,
    required this.meta,
    required this.amount,
    this.hasReceipt = false,
    this.isIncome = false,
    this.showSeparator = false,
    this.onTap,
    this.onDelete,
    this.dismissId,
  }) : assert(onDelete == null || dismissId != null,
            'Swipe to delete needs a dismissId');

  final Widget leading; // usually IconTile.category(...)
  final String title;
  final String meta;
  final String amount; // already formatted, e.g. "₱486.00"
  final bool hasReceipt; // shows a small receipt icon before [meta]
  final bool isIncome; // shows the amount in green with a "+"
  final bool showSeparator; // line under the row (not on the last one)
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final String? dismissId;

  @override
  Widget build(BuildContext context) {
    final row = Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: showSeparator
              ? const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.hairline)),
                )
              : null,
          child: Row(
            children: [
              leading,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppText.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (hasReceipt) ...[
                          const Icon(Icons.receipt_long_rounded,
                              size: 14, color: AppColors.inkSecondary),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Flexible(
                          child: Text(
                            meta,
                            style: AppText.footnote
                                .copyWith(color: AppColors.inkSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isIncome ? '+$amount' : amount,
                style: AppText.headline.copyWith(
                  color: isIncome ? AppColors.link : AppColors.ink,
                  fontFeatures: AppText.tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (onDelete == null) return row;

    // Swipe left reveals the red Delete area, like v4.
    return Dismissible(
      key: ValueKey('txn-$dismissId'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete!(),
      background: Container(
        color: AppColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline_rounded, color: Colors.white),
            Text('Delete',
                style: AppText.subheadline.copyWith(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      child: row,
    );
  }
}
