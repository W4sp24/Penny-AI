import 'package:flutter/material.dart';

/// Spacing on the v4 8-point grid (4-point steps).
class AppSpacing {
  AppSpacing._();

  static const xs = 4.0; // icon to label
  static const sm = 8.0; // inside chips and rows
  static const md = 12.0; // between related items
  static const lg = 16.0; // screen margins, card padding
  static const xl = 20.0; // card to card
  static const xxl = 24.0; // section to section
  static const xxxl = 32.0; // large breaks

  /// Every tappable thing is at least this tall and wide.
  static const minTap = 44.0;
}

/// Corner radii from the v4 tokens.
class AppRadius {
  AppRadius._();

  static const small = 8.0; // small tiles
  static const medium = 12.0; // buttons, fields
  static const card = 16.0; // cards
  static const sheet = 24.0; // sheet tops
}

/// The soft two-layer shadow v4 puts under cards.
class AppShadows {
  AppShadows._();

  static const card = [
    BoxShadow(color: Color(0x0D101828), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x12101828), offset: Offset(0, 8), blurRadius: 24),
  ];
}
