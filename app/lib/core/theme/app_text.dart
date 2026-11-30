import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The iOS v4 type scale (size / line height / weight).
/// The font is the phone's system font: SF on iPhone, Roboto on Android.
class AppText {
  AppText._();

  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight, [
    double tracking = 0, // in em, like the design
  ]) => TextStyle(
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    letterSpacing: tracking * size,
    color: AppColors.ink,
  );

  /// The amount in the Add sheet, and the one on the green Budget card.
  static final amount = _style(52, 56, FontWeight.w700, -0.03);
  static final heroAmount = _style(44, 48, FontWeight.w700, -0.03);

  static final largeTitle = _style(34, 41, FontWeight.w700, -0.022);
  static final title1 = _style(28, 34, FontWeight.w700, -0.022);
  static final title2 = _style(22, 28, FontWeight.w700, -0.015);
  static final title3 = _style(20, 25, FontWeight.w600);
  static final headline = _style(17, 22, FontWeight.w600, -0.01);
  static final body = _style(17, 22, FontWeight.w400, -0.01);
  static final callout = _style(16, 21, FontWeight.w400);
  static final subheadline = _style(15, 20, FontWeight.w400);
  static final footnote = _style(13, 18, FontWeight.w400);
  static final caption1 = _style(12, 16, FontWeight.w400);
  static final caption2 = _style(11, 13, FontWeight.w500);

  /// Small grey labels above fields and sections ("Category", "Amount").
  static final fieldLabel = footnote.copyWith(
    fontWeight: FontWeight.w600,
    color: AppColors.inkSecondary,
  );

  /// Use for amounts so the digits line up in lists.
  static const tabular = [FontFeature.tabularFigures()];
}
