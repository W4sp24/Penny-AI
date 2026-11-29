import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

/// An icon button on the right of the nav bar (e.g. Scan, Add).
class NavBarIcon {
  const NavBarIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
}

/// The v4 navigation bar. Put it at the top of a screen's body; it adds the
/// status-bar padding itself.
///
/// - `large: true` (Dashboard, History): a big 34pt title under a row of
///   icons and an optional avatar.
/// - `large: false` (form, Scan): a centered title with a text button on
///   each side, e.g. "Cancel" and "Save".
class PennyNavBar extends StatelessWidget {
  const PennyNavBar({
    super.key,
    required this.title,
    this.large = false,
    this.leadingLabel,
    this.onLeading,
    this.showBackArrow = false,
    this.actionLabel,
    this.onAction,
    this.icons = const [],
    this.avatarLetter,
    this.onAvatar,
    this.dark = false,
  });

  final String title;
  final bool large;

  /// Left side text button ("Cancel", "Retake"). With [showBackArrow] it
  /// shows a "<" before the text, like an iOS back button.
  final String? leadingLabel;
  final VoidCallback? onLeading;
  final bool showBackArrow;

  /// Right side text button ("Save", "Add"). Greyed out when [onAction]
  /// is null.
  final String? actionLabel;
  final VoidCallback? onAction;

  final List<NavBarIcon> icons;

  /// The round profile button (large bar only). Shows one letter.
  final String? avatarLetter;
  final VoidCallback? onAvatar;

  /// White text for the dark camera screen.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final tint = dark ? Colors.white : AppColors.link;
    final ink = dark ? Colors.white : AppColors.ink;
    final topPadding = MediaQuery.paddingOf(context).top;

    final leading = leadingLabel == null
        ? const SizedBox.shrink()
        : _TextAction(
            label: leadingLabel!,
            color: tint,
            onPressed: onLeading,
            backArrow: showBackArrow,
            bold: false,
          );

    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final i in icons)
          IconButton(
            onPressed: i.onPressed,
            tooltip: i.tooltip,
            icon: Icon(i.icon, color: tint, size: 24),
            constraints: const BoxConstraints(
                minWidth: AppSpacing.minTap, minHeight: AppSpacing.minTap),
          ),
        if (actionLabel != null)
          _TextAction(
            label: actionLabel!,
            color: onAction == null ? AppColors.inkTertiary : tint,
            onPressed: onAction,
            bold: true,
          ),
        if (large && avatarLetter != null) _Avatar(avatarLetter!, onAvatar),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: AppSpacing.minTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Align(alignment: Alignment.centerLeft, child: leading),
                  ),
                  if (!large)
                    Text(title, style: AppText.headline.copyWith(color: ink)),
                  Expanded(
                    child: Align(alignment: Alignment.centerRight, child: trailing),
                  ),
                ],
              ),
            ),
          ),
          if (large)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 9),
              child: Text(title, style: AppText.largeTitle.copyWith(color: ink)),
            ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    required this.color,
    required this.onPressed,
    required this.bold,
    this.backArrow = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool bold;
  final bool backArrow;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: color,
        minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: AppText.body.copyWith(
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (backArrow) const Icon(Icons.chevron_left_rounded, size: 28),
          Text(label),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.letter, this.onTap);

  final String letter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Profile and settings',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: AppSpacing.minTap,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, AppColors.greenSoft],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x24101828),
                      offset: Offset(0, 2),
                      blurRadius: 8),
                ],
              ),
              child: Text(
                letter.toUpperCase(),
                style: AppText.subheadline.copyWith(
                  color: AppColors.greenSoftText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
