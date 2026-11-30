import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text.dart';

export 'app_colors.dart';
export 'app_motion.dart';
export 'app_spacing.dart';
export 'app_text.dart';

/// The app-wide theme, built from the iOS v4 tokens. The same look is used
/// on iPhone and Android.
class AppTheme {
  AppTheme._();

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary: AppColors.green,
      onPrimary: AppColors.ink,
      secondary: AppColors.penny,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.danger,
      onError: Colors.white,
    ),
    textTheme: TextTheme(
      displaySmall: AppText.largeTitle,
      headlineMedium: AppText.title1,
      headlineSmall: AppText.title2,
      titleLarge: AppText.title3,
      titleMedium: AppText.headline,
      bodyLarge: AppText.body,
      bodyMedium: AppText.subheadline,
      bodySmall: AppText.footnote,
      labelLarge: AppText.headline,
      labelMedium: AppText.footnote,
      labelSmall: AppText.caption2,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.link,
      selectionHandleColor: AppColors.link,
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.link),
    // The dark "Transaction deleted · Undo" toast from History.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: AppText.subheadline.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: AppColors.green,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: AppColors.surface,
      headerBackgroundColor: AppColors.green,
      headerForegroundColor: AppColors.ink,
    ),
  );
}
