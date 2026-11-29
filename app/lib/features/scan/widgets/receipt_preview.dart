import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// The receipt photo at the top of Review. Tap it to make it bigger, tap
/// again to shrink it back.
class ReceiptPreview extends StatefulWidget {
  const ReceiptPreview({super.key, required this.photo});

  final File photo;

  @override
  State<ReceiptPreview> createState() => _ReceiptPreviewState();
}

class _ReceiptPreviewState extends State<ReceiptPreview> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    return Semantics(
      button: true,
      label: _big ? 'Shrink the receipt photo' : 'Enlarge the receipt photo',
      child: GestureDetector(
        onTap: () => setState(() => _big = !_big),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          height: screen * (_big ? 0.62 : 0.32),
          width: double.infinity,
          color: AppColors.cameraPanel,
          padding: EdgeInsets.fromLTRB(
              24, MediaQuery.paddingOf(context).top + 8, 24, 32),
          child: Image.file(widget.photo, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
