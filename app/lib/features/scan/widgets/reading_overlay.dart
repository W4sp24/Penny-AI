import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// Covers the sheet while Penny reads the receipt: the photo, with corner
/// brackets that tighten onto it.
class ReadingOverlay extends StatelessWidget {
  const ReadingOverlay({super.key, required this.photo});

  final File photo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: AppColors.cameraPanel,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 32),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 286 / 400,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 1.25, end: 1),
                        duration: AppMotion.of(
                          context,
                          const Duration(milliseconds: 350),
                        ),
                        curve: AppMotion.standard,
                        builder: (context, scale, photo) => Stack(
                          fit: StackFit.expand,
                          children: [
                            photo!,
                            Transform.scale(
                              scale: scale,
                              child: const ScanBrackets(),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Image.file(
                            photo,
                            fit: BoxFit.contain,
                            cacheWidth: 900,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) => const SizedBox(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const SizedBox.square(
                  dimension: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Penny is reading your receipt…',
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'This takes a few seconds.',
                  style: AppText.subheadline.copyWith(
                    color: AppColors.onCameraMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
