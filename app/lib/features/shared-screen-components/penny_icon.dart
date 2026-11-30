import 'package:flutter/material.dart';

/// Penny's mark: a speech bubble holding a ₱ ("type a sentence, get a
/// transaction"). Drawn on a 24 x 24 grid and scaled to [size].
class PennyMark extends StatelessWidget {
  const PennyMark({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PennyMarkPainter(color),
    );
  }
}

class _PennyMarkPainter extends CustomPainter {
  const _PennyMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    const corner = Radius.circular(3);
    final bubble = Path()
      ..moveTo(5, 4)
      ..lineTo(19, 4)
      ..arcToPoint(const Offset(22, 7), radius: corner)
      ..lineTo(22, 15)
      ..arcToPoint(const Offset(19, 18), radius: corner)
      ..lineTo(12.5, 18)
      ..lineTo(8, 21.5)
      ..lineTo(8, 18)
      ..lineTo(5, 18)
      ..arcToPoint(const Offset(2, 15), radius: corner)
      ..lineTo(2, 7)
      ..arcToPoint(const Offset(5, 4), radius: corner)
      ..close();
    canvas.drawPath(
      bubble,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    final peso = TextPainter(
      text: TextSpan(
        text: '₱',
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    peso.paint(canvas, Offset(12 - peso.width / 2, 11 - peso.height / 2));
    peso.dispose();
  }

  @override
  bool shouldRepaint(_PennyMarkPainter old) => old.color != color;
}
