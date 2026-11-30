import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// "Receipt photo" row shown when editing a transaction that came from a
/// scan. The photo itself opens from the row in History.
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({super.key});

  @override
  Widget build(BuildContext context) {
    return GroupedCard(
      children: [
        GroupedRow(
          leading: const ReceiptThumb(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Receipt photo', style: AppText.body),
              Text(
                'Saved with this transaction',
                style: AppText.footnote.copyWith(color: AppColors.inkSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
