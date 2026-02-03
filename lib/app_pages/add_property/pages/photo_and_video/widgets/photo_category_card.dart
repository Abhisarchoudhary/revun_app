import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PhotoCategoryCard extends StatelessWidget {
  final String title;
  final List<String> photos;
  final VoidCallback? onTap;

  const PhotoCategoryCard({
    super.key,
    required this.title,
    required this.photos,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 173.w,
        height: 173.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFF3F4F6), // Light grey from Figma
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Collage Content
              Row(
                children: [
                  // Main Image (Left Half)
                  Expanded(
                    child: _buildImage(
                      photos.isNotEmpty ? photos[0] : null,
                      width: 86.w, 
                      height: 173.h,
                    ),
                  ),
                  SizedBox(width: 1.w), // Gap
                  // Right Half (Two small images)
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _buildImage(
                            photos.length > 1 ? photos[1] : null,
                            width: 86.w,
                            height: 86.h,
                          ),
                        ),
                        SizedBox(height: 1.h), // Gap
                        Expanded(
                          child: _buildImage(
                            photos.length > 2 ? photos[2] : null,
                            width: 86.w,
                            height: 86.h,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Title Overlay (Bottom)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      height: 32.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(16.r), // Match card radius? Figma says 8 but card is 16. I'll use 16 to match corners.
                        ),
                      ),
                      child: Text(
                        title,
                        style: AppTextStyleSU.regular16(
                          Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String? path, {required double width, required double height}) {
    if (path == null) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFFF3F4F6), // Placeholder color
        child: const Icon(Icons.image, color: Colors.grey),
      );
    }
    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: const Color(0xFFF3F4F6),
        child: const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }
}
