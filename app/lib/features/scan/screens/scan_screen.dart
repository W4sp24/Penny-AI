import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';
import '../receipt_capture.dart';

/// Screen 5: the dark scan screen. Normally "Scan" opens the phone's camera
/// directly (see [captureReceipt]) and this screen never shows. It opens
/// when camera access is off: it says how to fix that, and offers the
/// gallery, another try, or the manual form.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppText.subheadline.copyWith(color: AppColors.onCameraMuted);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.cameraPanel,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      'Scan receipt',
                      style: AppText.headline.copyWith(color: Colors.white),
                    ),
                    Positioned(
                      left: 8,
                      child: TextButton(
                        onPressed: () => _close(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          textStyle: AppText.body,
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(52, 16, 52, 24),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 286 / 400,
                    child: ScanBrackets(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.no_photography_outlined,
                                size: 64,
                                color: AppColors.onCameraMuted,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'Penny needs your camera',
                                style: AppText.headline.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SizedBox(
                                width: 230,
                                child: Text(
                                  'Camera access is off for Penny AI. Turn it '
                                  'on in Settings, or pick a photo you '
                                  'already took.',
                                  textAlign: TextAlign.center,
                                  style: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: AppColors.camera,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    children: [
                      Text(
                        'Lay the receipt flat in good light. Penny reads the '
                        'store, date and total.',
                        textAlign: TextAlign.center,
                        style: muted,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _PhotosButton(
                                onTap: () => captureReceipt(
                                  context,
                                  source: ImageSource.gallery,
                                  replace: true,
                                ),
                              ),
                            ),
                          ),
                          _Shutter(
                            onTap: () => captureReceipt(context, replace: true),
                          ),
                          const Expanded(child: SizedBox()),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton.icon(
                        onPressed: () =>
                            context.pushReplacement('/transactions/new'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, AppSpacing.minTap),
                          textStyle: AppText.subheadline.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        icon: const Icon(Icons.keyboard_outlined, size: 20),
                        label: const Text('Enter manually'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotosButton extends StatelessWidget {
  const _PhotosButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 56),
        textStyle: AppText.footnote.copyWith(fontWeight: FontWeight.w600),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_outlined, size: 24),
          SizedBox(height: 4),
          Text('Photos'),
        ],
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Take photo of receipt',
      child: GestureDetector(
        onTap: onTap,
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
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
