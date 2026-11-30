import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// The Budget shortcut to Penny: opens the Add sheet ready to type.
class TellPennyRow extends StatelessWidget {
  const TellPennyRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.pennyEdge, width: 0.5),
          ),
          child: Row(
            children: [
              const IconTile.penny(size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Try “lunch 180 at Jollibee”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.subheadline.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.pennySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Tell Penny',
                  style: AppText.subheadline.copyWith(
                    color: AppColors.pennyText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
