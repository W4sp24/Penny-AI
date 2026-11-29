import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// The four green corner guides from the v4 Scan board, around a receipt
/// icon. The real camera opens full screen (image_picker), so this is a
/// guide for how to hold the receipt, not a live preview.
class ViewfinderFrame extends StatelessWidget {
  const ViewfinderFrame({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 286 / 400,
      child: CustomPaint(
        painter: _CornersPainter(),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long_rounded,
                  size: 72, color: AppColors.onCameraMuted),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Fit the whole receipt\ninside the corners',
                textAlign: TextAlign.center,
                style: AppText.subheadline.copyWith(color: AppColors.onCameraMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const arm = 44.0; // length of each corner line
    const r = 16.0; // corner roundness
    final w = size.width;
    final h = size.height;

    // Top left, top right, bottom left, bottom right.
    canvas.drawPath(
        Path()
          ..moveTo(0, arm)
          ..lineTo(0, r)
          ..quadraticBezierTo(0, 0, r, 0)
          ..lineTo(arm, 0),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(w - arm, 0)
          ..lineTo(w - r, 0)
          ..quadraticBezierTo(w, 0, w, r)
          ..lineTo(w, arm),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(0, h - arm)
          ..lineTo(0, h - r)
          ..quadraticBezierTo(0, h, r, h)
          ..lineTo(arm, h),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(w - arm, h)
          ..lineTo(w - r, h)
          ..quadraticBezierTo(w, h, w, h - r)
          ..lineTo(w, h - arm),
        paint);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}
