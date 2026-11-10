import 'package:flutter/material.dart';

class KaabaBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = const Color(0xFFEAA72A).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final darkKaabaPaint = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.fill;

    final rect = Rect.fromLTWH(
      size.width * 0.55,
      size.height * 0.3,
      size.width * 0.3,
      size.height * 0.5,
    );
    canvas.drawRect(rect, darkKaabaPaint);

    final bandRect = Rect.fromLTWH(
      size.width * 0.55,
      size.height * 0.38,
      size.width * 0.3,
      size.height * 0.06,
    );
    canvas.drawRect(
      bandRect,
      Paint()
        ..color = const Color(0xFFEAA72A)
        ..style = PaintingStyle.fill,
    );

    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.1),
      Offset(size.width * 0.52, size.height * 0.8),
      goldPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.88, size.height * 0.1),
      Offset(size.width * 0.88, size.height * 0.8),
      goldPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
