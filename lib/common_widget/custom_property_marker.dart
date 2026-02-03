import 'package:flutter/material.dart';

class CustomPropertyMarker extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color backgroundColor;
  final double fontSize;

  const CustomPropertyMarker({
    super.key,
    required this.text,
    this.textColor = const Color(0xFF001D3D), // dark navy text
    this.backgroundColor = Colors.white,      // white bubble background
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Bubble
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Pointer
        Positioned(
          bottom: -6,
          left: 0,
          right: 0,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: CustomPaint(
              size: const Size(16, 10),
              painter: BubblePointerPainter(backgroundColor),
            ),
          ),
        ),
      ],
    );
  }
}

// Pointer painter for the bottom triangle
class BubblePointerPainter extends CustomPainter {
  final Color color;

  BubblePointerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;

    final Path path = Path()
      ..moveTo(0, 0) // Start at the top-left
      ..lineTo(size.width / 2, size.height) // Draw to the bottom center
      ..lineTo(size.width, 0) // Draw to the top-right
      ..close(); // Close the path

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

//   @override
//   void paint(Canvas canvas, Size size) {
//     final Paint paint = Paint()..color = color;
//     final Path path = Path()
//       ..moveTo(0, 0)
//       ..lineTo(size.width / 2, size.height)
//       ..lineTo(size.width, 0)
//       ..close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
