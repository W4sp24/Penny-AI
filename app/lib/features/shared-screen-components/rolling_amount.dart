import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A big amount with a smaller, paler "₱" and cents. When the value
/// changes, the old one moves up and fades while the new one rises in.
class RollingAmount extends StatelessWidget {
  const RollingAmount({
    super.key,
    required this.text,
    required this.style,
    required this.smallSize,
  });

  final String text; // already formatted, e.g. "−₱12,480.00"
  final TextStyle style;
  final double smallSize;

  @override
  Widget build(BuildContext context) {
    final symbolEnd = text.indexOf(RegExp(r'\d'));
    final dot = text.lastIndexOf('.');
    final big = style.copyWith(fontFeatures: AppText.tabular);
    final small = big.copyWith(
      fontSize: smallSize,
      height: 1,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: style.color?.withValues(alpha: 0.62),
    );
    return AnimatedSwitcher(
      duration: AppMotion.of(context, const Duration(milliseconds: 200)),
      switchInCurve: AppMotion.standard,
      switchOutCurve: AppMotion.standard,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        // The incoming value starts below, the outgoing one leaves upwards.
        final incoming = child.key == ValueKey(text);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, incoming ? 0.35 : -0.35),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: FittedBox(
        key: ValueKey(text),
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            style: big,
            children: [
              TextSpan(text: text.substring(0, symbolEnd), style: small),
              TextSpan(text: text.substring(symbolEnd, dot)),
              TextSpan(text: text.substring(dot), style: small),
            ],
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
