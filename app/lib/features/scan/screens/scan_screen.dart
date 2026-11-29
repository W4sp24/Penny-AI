import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';
import '../widgets/shutter_bar.dart';
import '../widgets/viewfinder_frame.dart';

/// Screen 5: Scan. The shutter opens the phone's own camera and "Photos"
/// opens the gallery (both through image_picker). The picked photo goes
/// to Review, which uploads it and shows what Penny read.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  bool _cameraDenied = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(source: source);
      if (photo == null || !mounted) return; // the person backed out
      context.pushReplacement('/review', extra: File(photo.path));
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
        setState(() => _cameraDenied = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't open the camera. Try again.")),
        );
      }
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _typeIt() => context.pushReplacement('/transactions/new');

  @override
  Widget build(BuildContext context) {
    if (_cameraDenied) return _deniedView();

    return Scaffold(
      backgroundColor: AppColors.camera,
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.cameraPanel,
              child: Column(
                children: [
                  PennyNavBar(
                    title: 'Scan receipt',
                    leadingLabel: 'Cancel',
                    onLeading: _close,
                    dark: true,
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(52, 24, 52, 32),
                      child: Center(child: ViewfinderFrame()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ShutterBar(
            onShutter: () => _pick(ImageSource.camera),
            onPhotos: () => _pick(ImageSource.gallery),
            onTypeIt: _typeIt,
          ),
        ],
      ),
    );
  }

  /// Shown when camera access is off (v4 "Penny needs your camera").
  Widget _deniedView() {
    return Scaffold(
      body: Column(
        children: [
          PennyNavBar(
            title: 'Scan receipt',
            leadingLabel: 'Cancel',
            onLeading: _close,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 48),
              child: EmptyState(
                icon: Icons.no_photography_outlined,
                title: 'Penny needs your camera',
                body: "Camera access is off for Penny AI, so it can't read "
                    'receipts yet. Turn it on in Settings, or pick a photo '
                    'you already took.',
                primaryLabel: 'Choose from Photos',
                primaryIcon: Icons.photo_library_outlined,
                onPrimary: () => _pick(ImageSource.gallery),
                secondaryLabel: 'Type it in instead',
                onSecondary: _typeIt,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
