import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';

/// The big centered amount at the top of the form (v4 "Amount" card).
class AmountInput extends StatelessWidget {
  const AmountInput({
    super.key,
    required this.controller,
    required this.help,
    this.label = 'Amount',
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String help; // the hint under the number, e.g. "Now pick a category"
  final String label;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Text(label, style: AppText.fieldLabel),
          const SizedBox(height: AppSpacing.xs),
          // "₱" and the number sit together in the middle of the card.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('₱', style: AppText.largeTitle),
              IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 24),
                  child: TextField(
                    controller: controller,
                    autofocus: autofocus,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    // Digits with at most one dot and two decimals.
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    style: AppText.largeTitle
                        .copyWith(fontFeatures: AppText.tabular),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      hintText: '0',
                      hintStyle: AppText.largeTitle
                          .copyWith(color: const Color(0xFF9AA4B2)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(help,
              style: AppText.footnote.copyWith(color: AppColors.inkSecondary)),
        ],
      ),
    );
  }
}
