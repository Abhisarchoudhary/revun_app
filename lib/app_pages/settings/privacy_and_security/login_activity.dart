import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class LoginActivityScreen extends StatefulWidget {
  const LoginActivityScreen({super.key});

  @override
  State<LoginActivityScreen> createState() => _LoginActivityScreenState();
}

class _LoginActivityScreenState extends State<LoginActivityScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Login activity"),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              18.verticalSpace,
              // 1. Page Title
              Text(
                'Login activity',
                style: AppTextStyleSU.bold24(AppColors.primaryColor),
              ),
              18.verticalSpace,

              // 2. Page Description
              Text(
                "You've logged on this device within the last 30 days. You might see multiple logins.",
                style: AppTextStyleSU.regular16(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.4),
              ),
              30.verticalSpace,

              // 3. Device Cards
              _buildDeviceCard(
                deviceName: 'iPhone 16 Pro',
                lastLogin: 'Last logged in at 9:41 am,\n03/12/2025.',
                location: 'Toronto, Canada',
              ),
              16.verticalSpace,

              _buildDeviceCard(
                deviceName: 'iPhone XS',
                lastLogin: 'Last logged in at 10:20 pm,\n28/11/2025.',
                location: 'Toronto, Canada',
              ),

              const SizedBox(height: 40),

              // 4. Log out all devices (Footer)
              Center(
                child: TextButton(
                  onPressed: () {
                    showLogoutDialog(context);
                  },
                  child: Text(
                    'Log out of all devices',
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceCard({
    required String deviceName,
    required String lastLogin,
    required String location,
  }) {
    // Using a CustomPaint to achieve the dashed border effect shown in the image
    return CustomPaint(
      painter: DashedBorderPainter(
        color: AppColors.backButtonBorderColor,
        strokeWidth: 1.0,
        dashPattern: [6, 4], // 6px line, 4px space
        radius: const Radius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          // No solid border here, strictly handled by painter
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Container
            Container(
              width: 48.sp,
              height: 48.sp,
              decoration: BoxDecoration(
                color: AppColors.selectedBGColor,
                shape: BoxShape.circle,
                // borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImagePath.settingsPhoneIcon,
                    height: 26.h,
                    width: 26.w,
                  ),
                ],
              ),
            ),
            SizedBox(width: 16.w),

            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deviceName,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                    ).copyWith(
                      fontWeight: FontWeight.w700, // Bold for device name
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    lastLogin,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    location,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                ],
              ),
            ),

            // Logout Action
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: Alignment.topRight,
              ),
              child: Text(
                'Logout',
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- HELPER: CUSTOM DASHED BORDER PAINTER ---
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;
  final Radius radius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    required this.dashPattern,
    this.radius = Radius.zero,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

    RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radius,
    );

    Path path = Path()..addRRect(rrect);
    Path dashedPath = _toDashedPath(path);
    canvas.drawPath(dashedPath, paint);
  }

  Path _toDashedPath(Path originalPath) {
    final Path dashedPath = Path();
    final PathMetrics metrics = originalPath.computeMetrics();

    for (final PathMetric metric in metrics) {
      double distance = 0.0;
      int index = 0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = dashPattern[index % dashPattern.length];
        if (draw) {
          dashedPath.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
        index++;
      }
    }
    return dashedPath;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0), // Rounded corners
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent, // Removes Material 3 tint
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Wrap content height
            children: [
              // 1. Title
              Text(
                'Logout from all devices?',
                textAlign: TextAlign.center,
                style: AppTextStyleSU.bold18(AppColors.primaryColor),
              ),
              const SizedBox(height: 16),

              // 2. Body Text
              Text(
                'You will be logged out from this device too. You can still access your information by logging in.',
                textAlign: TextAlign.center,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(
                  height: 1.5, // Line height for readability
                ),
              ),
              const SizedBox(height: 32),

              // 3. Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Cancel Button
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),

                  // Logout Button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        // Perform logout logic here
                        Navigator.of(context).pop();
                        print("User logged out");
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Logout',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
