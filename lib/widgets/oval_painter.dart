import 'package:flutter/material.dart';

class EdgeOvalsPainter extends CustomPainter {
  final double ovalWidth;
  final double ovalHeight;

  EdgeOvalsPainter({this.ovalWidth = 400, this.ovalHeight = 100});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint rightPaint = Paint()
      ..color = Color.fromARGB(255, 255, 222, 99)
      ..style = PaintingStyle.fill;

    final Paint leftPaint = Paint()
      ..color = Color.fromARGB(255, 255, 222, 99)
      ..style = PaintingStyle.fill;

    // Right upper edge oval - pointing diagonally towards center
    canvas.save();
    // Move to right upper corner
    canvas.translate(size.width, 0);
    // Rotate 135 degrees (pointing down-left towards center)
    canvas.rotate(135 * 3.14159 / 180);
    final rightOval = Rect.fromLTWH(
      -ovalWidth * 0.65, // Adjust positioning
      -ovalHeight / 2,
      ovalWidth,
      ovalHeight,
    );
    canvas.drawOval(rightOval, rightPaint);
    canvas.restore();

    // Left bottom edge oval - pointing diagonally towards center
    canvas.save();
    // Move to left bottom corner
    canvas.translate(0, size.height);
    // Rotate -45 degrees (pointing up-right towards center)
    canvas.rotate(-45 * 3.14159 / 180);
    final leftOval = Rect.fromLTWH(
      -ovalWidth * 0.65, // Adjust positioning
      -ovalHeight / 2,
      ovalWidth,
      ovalHeight,
    );
    canvas.drawOval(leftOval, leftPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EdgeOvalsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SizedBox.expand(
        child: CustomPaint(
          painter: EdgeOvalsPainter(ovalWidth: 500, ovalHeight: 200),
        ),
      ),
    );
  }
}
