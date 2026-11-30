import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'grouped_card.dart';
import 'receipt_thumb.dart';

/// One transaction in a list: icon tile, store name, a grey meta line
/// ("Food · Receipt saved"), a small receipt if there is one, and the amount.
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
  }) : assert(
         onDelete == null || dismissId != null,
         'Swipe to delete needs a dismissId',
       );

  final Widget leading; // usually IconTile.category(...)
  final String title;
  final String meta;
  final String amount; // already formatted, e.g. "₱486.00"
  final bool hasReceipt; // shows the little receipt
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
        splashFactory: NoSplash.splashFactory,
        highlightColor: const Color(0xFFE9EEF0),
        child: GroupedRow(
          leading: leading,
          showSeparator: showSeparator,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      meta,
                      style: AppText.footnote.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (hasReceipt) ...[
                const ReceiptThumb(),
                const SizedBox(width: AppSpacing.md),
              ],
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

    // Swipe left reveals the red Delete area.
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
            Text(
              'Delete',
              style: AppText.subheadline.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      child: row,
    );
  }
}
