import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Full-screen dark layer with a spinner while Penny reads the receipt.
class ReadingOverlay extends StatelessWidget {
  const ReadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        color: AppColors.ink.withValues(alpha: 0.9),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 44,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Penny is reading your receipt…',
              style: AppText.headline.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'This takes a few seconds.',
              style: AppText.subheadline.copyWith(color: AppColors.onCameraMuted),
            ),
          ],
        ),
      ),
    );
  }
}
