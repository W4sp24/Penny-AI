import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The soft mint-to-pale wash behind the tab screens (Dashboard, History).
/// Other screens just use the plain background color from the theme.
class MintBackground extends StatelessWidget {
  const MintBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.washTop, AppColors.washMid, AppColors.background],
          stops: [0.0, 0.19, 0.5],
        ),
      ),
      child: child,
    );
  }
}
