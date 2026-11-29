import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// "Receipt photo" row shown when editing a transaction that came from a
/// scan. It only tells the person a photo is saved; viewing the photo is
/// out of scope for the demo.
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({super.key});

  @override
  Widget build(BuildContext context) {
    return GroupedCard(
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const IconTile(
                icon: Icons.receipt_long_rounded,
                color: Color(0xFF364152),
                background: AppColors.fill,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Receipt photo', style: AppText.body),
                    Text(
                      'Saved with this transaction',
                      style: AppText.footnote
                          .copyWith(color: AppColors.inkSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
