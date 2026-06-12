import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class CustomClusterWidget extends StatelessWidget {
  final int count;
  final bool isNew;

  const CustomClusterWidget({
    required this.count,
    required this.isNew,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bubble background for the date
          Container(
            padding: EdgeInsets.fromLTRB(7.w, 8.h, 7.w, 6.h),
            // padding: EdgeInsets.symmetric(vertical: 6.0.h),
            decoration: BoxDecoration(
              color: Colors.white, // Bubble background color
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: AppColors.textClayColor),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImagePath.buildingMarkerIcon,
                    width: 24.w,
                    height: 14.h,
                  ),
                  4.horizontalSpace,
                  Text(
                    "$count Units",
                    style:
                        count > 10
                            ? AppTextStyleSU.regular16(AppColors.primaryText)
                            : AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                ],
              ),
            ),
          ),

          // Pointer at the bottom of the bubble
          Positioned(
            bottom: -6, // Adjust the vertical position of the pointer
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.bottomCenter, // Center the pointer
              child: CustomPaint(
                size: const Size(16, 10), // Width and height of the pointer
                painter: PointerPainter(Colors.white),
              ),
            ),
          ),

          if (isNew)
            Positioned(
              top: -10,
              right: 8,
              child: Container(
                width: 34,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.newPrimaryColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  AppLocalizations.of(context).commonNew,
                  style: AppTextStyleSU.semiBold12(AppColors.textWhiteColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Custom Painter for the downward pointer
class PointerPainter extends CustomPainter {
  final Color color;

  PointerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;

    final Path path =
        Path()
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
