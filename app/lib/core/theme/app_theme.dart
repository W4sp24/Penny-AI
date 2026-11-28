import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();


  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    useMaterial3: true,
  );
}
