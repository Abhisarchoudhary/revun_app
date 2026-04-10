import 'package:flutter/material.dart';

/// Created by Lovepreet Singh on 28/06/22.

class HoleClipper extends CustomClipper<Path> {
  final double width;
  final double height;

  const HoleClipper({required this.width, required this.height});

  @override
  Path getClip(Size size) {
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromLTRBR(
          0,
          0,
          size.width,
          size.height,
          const Radius.circular(16),
        ),
      ),
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(size.width / 2, size.height / 2),
              width: width,
              height: height,
            ),
            const Radius.circular(16),
          ),
        )
        ..close(),
    );
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}
