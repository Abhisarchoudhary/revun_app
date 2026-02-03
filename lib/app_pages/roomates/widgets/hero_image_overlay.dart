import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HeroImageOverlay extends StatelessWidget {
  final String imagePath;
  final String text;
  final double height;
  final Color overlayColor;
  final double blurIntensity;

  const HeroImageOverlay({
    super.key,
    required this.imagePath,
    required this.text,
    this.height = 220,
    this.overlayColor = const Color(0x4D001D3D), // #001D3D4D -> ARGB format
    this.blurIntensity = 15.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height.h,
      width: double.infinity,
      child: Stack(
        children: [
          // Background imagen
          Container(
            height: height.h,
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
