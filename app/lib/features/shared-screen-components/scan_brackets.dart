import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Four green corner brackets around its child.
class ScanBrackets extends StatelessWidget {
  const ScanBrackets({
    super.key,
    this.child,
    this.arm = 44,
    this.radius = 16,
    this.stroke = 4,
  });

  final Widget? child;
  final double arm; // length of each bracket's sides
  final double radius;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _BracketsPainter(arm, radius, stroke),
      child: child,
    );
  }
}

class _BracketsPainter extends CustomPainter {
  const _BracketsPainter(this.arm, this.radius, this.stroke);

  final double arm;
  final double radius;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final corner = Path()
      ..moveTo(0, arm)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(arm, 0);
    // The same corner, mirrored into all four corners.
    for (final (x, y) in [(1.0, 1.0), (-1.0, 1.0), (1.0, -1.0), (-1.0, -1.0)]) {
      canvas.save();
      canvas.translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0);
      canvas.scale(x, y);
      canvas.drawPath(corner, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BracketsPainter old) =>
      old.arm != arm || old.radius != radius || old.stroke != stroke;
}
