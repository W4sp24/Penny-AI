import 'package:flutter/material.dart';

/// Spacing on the 8-point grid (4-point steps).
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

/// Corner radii from the design tokens.
class AppRadius {
  AppRadius._();

  static const small = 8.0; // small tiles
  static const medium = 12.0; // segmented tracks
  static const button = 16.0; // buttons, inputs, banners
  static const card = 22.0; // grouped cards
  static const hero = 26.0; // the green Budget card
  static const sheet = 26.0; // sheet tops
}

/// The soft shadow under white cards: a hairline edge plus a wide blur.
class AppShadows {
  AppShadows._();

  static const card = [
    BoxShadow(color: Color(0x0F101828), spreadRadius: 0.5),
    BoxShadow(color: Color(0x0F101828), offset: Offset(0, 14), blurRadius: 32),
  ];

  /// The green glow under primary buttons.
  static const button = [
    BoxShadow(color: Color(0x4700A86B), offset: Offset(0, 10), blurRadius: 20),
  ];
}
