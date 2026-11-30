import 'package:flutter/material.dart';

/// A tiny drawn receipt that marks rows with a saved receipt photo.
class ReceiptThumb extends StatelessWidget {
  const ReceiptThumb({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line(double width, Color color) => Container(
      width: width,
      height: 2,
      margin: const EdgeInsets.only(bottom: 3),
      color: color,
    );
    return Semantics(
      label: 'Receipt attached',
      child: Container(
        width: 26,
        height: 34,
        padding: const EdgeInsets.fromLTRB(5, 6, 5, 2),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E6DD),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0x1A000000), width: 0.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E0B1F17),
              offset: Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(15, const Color(0xFFB8B3A5)),
            line(11, const Color(0xFFCFCABB)),
            line(15, const Color(0xFFCFCABB)),
            const Spacer(),
            Align(
              alignment: Alignment.centerRight,
              child: line(8, const Color(0xFF8F8A7B)),
            ),
          ],
        ),
      ),
    );
  }
}
