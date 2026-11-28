import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // TODO: final colors and typography from the Phase 2 wireframes.
  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    useMaterial3: true,
  );
}
