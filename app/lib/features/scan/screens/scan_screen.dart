import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../shared-screen-components/shared_components.dart';
import '../receipt_capture.dart';

/// Fallback for scanning. Normally "Scan receipt" opens the phone's camera
/// directly (see [captureReceipt]) and this screen never shows. It only
/// opens when camera access is off, explaining how to fix it and offering
/// the gallery or the manual form instead.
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
    return Scaffold(
      body: Column(
        children: [
          PennyNavBar(
            title: 'Scan receipt',
            leadingLabel: 'Cancel',
            onLeading: () => _close(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 48),
              child: FadeSlideIn(
                child: EmptyState(
                  icon: Icons.no_photography_outlined,
                  title: 'Penny needs your camera',
                  body:
                      "Camera access is off for Penny AI, so it can't read "
                      'receipts yet. Turn it on in Settings, or pick a photo '
                      'you already took.',
                  primaryLabel: 'Choose from Photos',
                  primaryIcon: Icons.photo_library_outlined,
                  onPrimary: () => captureReceipt(
                    context,
                    source: ImageSource.gallery,
                    replace: true,
                  ),
                  secondaryLabel: 'Type it in instead',
                  onSecondary: () =>
                      context.pushReplacement('/transactions/new'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
