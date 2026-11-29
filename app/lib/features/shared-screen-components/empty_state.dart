import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import 'icon_tile.dart';
import 'penny_button.dart';

/// A centered big icon, title, text and up to two buttons (v4 "EmptyState").
/// E.g. "No purchases yet" in History, "Penny needs your camera" on Scan.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.penny = false,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool penny; // violet tile instead of grey
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(
            icon: icon,
            size: 64,
            color: penny ? Colors.white : const Color(0xFF364152),
            background: penny ? AppColors.penny : AppColors.fill,
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              children: [
                Text(title, style: AppText.title2, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  body,
                  style: AppText.body.copyWith(color: AppColors.inkSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (primaryLabel != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            PennyButton(
              label: primaryLabel!,
              icon: primaryIcon,
              onPressed: onPrimary,
            ),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            PennyButton(
              label: secondaryLabel!,
              onPressed: onSecondary,
              variant: PennyButtonVariant.text,
            ),
          ],
        ],
      ),
    );
  }
}
