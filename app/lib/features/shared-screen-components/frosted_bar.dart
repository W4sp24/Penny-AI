import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The blurred bar at the bottom of a sheet that holds its main button.
class FrostedBar extends StatelessWidget {
  const FrostedBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
          decoration: const BoxDecoration(
            color: AppColors.frost,
            border: Border(
              top: BorderSide(color: AppColors.frostLine, width: 0.5),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
