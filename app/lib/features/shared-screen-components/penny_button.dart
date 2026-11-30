import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum PennyButtonVariant { primary, secondary, plain, text, destructive }

/// The v4 button. One primary (green) button per screen; everything else
/// is secondary, text or destructive.
///
/// Set [onPressed] to null to disable it. Set [loading] to show a spinner
/// and [loadingLabel] while something is saving.
class PennyButton extends StatefulWidget {
  const PennyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PennyButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.loadingLabel,
    this.expand = true,
    this.large = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PennyButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final String? loadingLabel;
  final bool expand; // full width
  final bool large; // 54 tall; false gives the 44-tall "regular" size

  @override
  State<PennyButton> createState() => _PennyButtonState();
}

/// Squishes slightly while held and springs back on release.
class _PennyButtonState extends State<PennyButton> {
  bool _pressed = false;

  String get label => widget.label;
  VoidCallback? get onPressed => widget.onPressed;
  PennyButtonVariant get variant => widget.variant;
  IconData? get icon => widget.icon;
  bool get loading => widget.loading;
  String? get loadingLabel => widget.loadingLabel;
  bool get expand => widget.expand;
  bool get large => widget.large;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final look = _lookFor(variant);
    final background = enabled ? look.background : _disabledBackground;
    final foreground = enabled ? look.foreground : AppColors.inkTertiary;
    final textStyle = (large ? AppText.headline : AppText.subheadline).copyWith(
      color: foreground,
      fontWeight: FontWeight.w600,
    );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: foreground,
              ),
            ),
          )
        else if (icon != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Icon(icon, size: 20, color: foreground),
          ),
        Flexible(
          child: Text(
            loading ? (loadingLabel ?? label) : label,
            style: textStyle,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final radius = BorderRadius.circular(large ? AppRadius.button : 14);
    final isPrimary = variant == PennyButtonVariant.primary && enabled;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1,
      duration: AppMotion.of(
        context,
        _pressed ? AppMotion.press : AppMotion.small,
      ),
      curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: large ? 54 : AppSpacing.minTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isPrimary ? null : background,
            gradient: isPrimary
                ? AppColors.buttonGradient
                : null,
            borderRadius: radius,
            boxShadow: isPrimary
                ? AppShadows.button
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              onHighlightChanged: (down) => setState(() => _pressed = down),
              borderRadius: radius,
              splashColor: look.pressed.withValues(alpha: 0.4),
              highlightColor: look.pressed.withValues(alpha: 0.4),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: variant == PennyButtonVariant.text ? 12 : 20,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color get _disabledBackground => variant == PennyButtonVariant.text
      ? Colors.transparent
      : AppColors.hairline;

  static _ButtonLook _lookFor(PennyButtonVariant variant) {
    switch (variant) {
      case PennyButtonVariant.primary:
        return const _ButtonLook(
          AppColors.green,
          AppColors.ink,
          AppColors.greenPressed,
        );
      case PennyButtonVariant.secondary:
        return const _ButtonLook(
          AppColors.greenSoft,
          AppColors.greenSoftText,
          Color(0xFFBBF3D0),
        );
      case PennyButtonVariant.plain: // white, next to a primary button
        return const _ButtonLook(
          Color(0xE6FFFFFF),
          AppColors.greenSoftText,
          AppColors.fill,
        );
      case PennyButtonVariant.text:
        return const _ButtonLook(
          Colors.transparent,
          AppColors.link,
          AppColors.fill,
        );
      case PennyButtonVariant.destructive:
        return const _ButtonLook(
          AppColors.dangerSoft,
          AppColors.dangerText,
          AppColors.dangerEdge,
        );
    }
  }
}

class _ButtonLook {
  const _ButtonLook(this.background, this.foreground, this.pressed);
  final Color background;
  final Color foreground;
  final Color pressed;
}
