import 'package:flutter/material.dart';

class RoundedRectanglePainter extends CustomPainter {
  final Paint paintRec;
  final double borderRadius;

  RoundedRectanglePainter(this.paintRec, {this.borderRadius = 20.0});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width,
      height: size.height,
    );

    final roundedRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(roundedRect, paintRec);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
