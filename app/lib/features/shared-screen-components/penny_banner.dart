import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import 'icon_tile.dart';
import 'penny_button.dart';

enum BannerTone { info, warning, error, offline, success, penny }

/// A message card with an icon, a title, a line of text and an optional
/// button (v4 "Banner"). E.g. "You're offline", or on Review,
/// "Penny wasn't sure about this one".
class PennyBanner extends StatelessWidget {
  const PennyBanner({
    super.key,
    required this.tone,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.actionLoading = false,
  });

  final BannerTone tone;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool actionLoading;

  @override
  Widget build(BuildContext context) {
    final look = _looks[tone]!;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: look.background,
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(color: look.edge),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tone == BannerTone.penny
                ? const IconTile.penny(size: 28)
                : IconTile(
                    icon: look.icon,
                    color: look.iconColor,
                    background: look.iconBackground,
                    size: 28,
                  ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.headline),
                  if (body != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      body!,
                      style: AppText.subheadline.copyWith(
                        color: tone == BannerTone.warning
                            ? const Color(0xFF93370D)
                            : AppColors.inkSecondary,
                      ),
                    ),
                  ],
                  if (actionLabel != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    PennyButton(
                      label: actionLabel!,
                      onPressed: onAction,
                      loading: actionLoading,
                      variant: PennyButtonVariant.secondary,
                      expand: false,
                      large: false,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _looks = {
    BannerTone.info: _BannerLook(AppColors.infoSoft, AppColors.infoEdge,
        Icons.info_outline_rounded, AppColors.info, Color(0xFFD1E9FF)),
    BannerTone.warning: _BannerLook(AppColors.warningSoft, AppColors.warningEdge,
        Icons.warning_amber_rounded, AppColors.warningText, Color(0xFFFEF0C7)),
    BannerTone.error: _BannerLook(AppColors.dangerSoft, AppColors.dangerEdge,
        Icons.error_outline_rounded, AppColors.dangerText, Color(0xFFFEE4E2)),
    BannerTone.offline: _BannerLook(AppColors.surface, AppColors.separator,
        Icons.wifi_off_rounded, Color(0xFF364152), AppColors.fill),
    BannerTone.success: _BannerLook(AppColors.successSoft, AppColors.successEdge,
        Icons.check_rounded, AppColors.meterOk, AppColors.greenSoft),
    BannerTone.penny: _BannerLook(AppColors.pennySoft, Color(0xFFDDD3FF),
        Icons.auto_awesome_rounded, Colors.white, AppColors.penny),
  };
}

class _BannerLook {
  const _BannerLook(this.background, this.edge, this.icon, this.iconColor,
      this.iconBackground);
  final Color background;
  final Color edge;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}
