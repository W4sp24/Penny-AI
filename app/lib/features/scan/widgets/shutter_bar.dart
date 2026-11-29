import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// The dark camera controls at the bottom of Scan: "Photos" on the left,
/// the round shutter in the middle, and "No receipt? Type it in" below.
class ShutterBar extends StatelessWidget {
  const ShutterBar({
    super.key,
    required this.onShutter,
    required this.onPhotos,
    required this.onTypeIt,
  });

  final VoidCallback onShutter; // opens the camera
  final VoidCallback onPhotos; // opens the gallery
  final VoidCallback onTypeIt; // goes to the manual form

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: AppColors.camera,
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Lay the receipt flat in good light. Penny reads the store, '
            'date and total.',
            textAlign: TextAlign.center,
            style: AppText.subheadline.copyWith(color: AppColors.onCameraMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _SmallButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Photos',
                    onTap: onPhotos,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Take photo of receipt',
                child: GestureDetector(
                  onTap: onShutter,
                  child: Container(
                    width: 76,
                    height: 76,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: onTypeIt,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
              textStyle: AppText.subheadline.copyWith(
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
            icon: const Icon(Icons.keyboard_alt_outlined, size: 20),
            label: const Text('No receipt? Type it in'),
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: SizedBox(
        width: 64,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppText.footnote.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
