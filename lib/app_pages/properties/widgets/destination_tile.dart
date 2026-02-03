import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class DestinationTile extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final GestureTapCallback onTap;
  final String? highlightText; // 👈 add this

  const DestinationTile({
    super.key,
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlightText, // 👈 add this
  });

  @override
  Widget build(BuildContext context) {
    // 👇 build RichText for highlighted title
    InlineSpan _buildHighlightedText() {
      if (highlightText == null || highlightText!.isEmpty) {
        return TextSpan(
          text: title,
          style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
        );
      }

      final lowerTitle = title.toLowerCase();
      final lowerQuery = highlightText!.toLowerCase();

      final startIndex = lowerTitle.indexOf(lowerQuery);
      if (startIndex == -1) {
        // no match found
        return TextSpan(
          text: title,
          style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
        );
      }

      final endIndex = startIndex + highlightText!.length;

      return TextSpan(
        children: [
          TextSpan(
            text: title.substring(0, startIndex),
            style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
          ),
          TextSpan(
            text: title.substring(startIndex, endIndex),
            style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor), // highlight color
          ),
          TextSpan(
            text: title.substring(endIndex),
            style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 54,
              height: 54,
              padding: subtitle != "City"
                  ? const EdgeInsets.all(9)
                  : EdgeInsets.symmetric(horizontal: 18.w, vertical: 15.h),
              decoration: BoxDecoration(
                color: AppColors.popUpBGColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SvgPicture.asset(iconPath),
            ),
            16.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  highlightText != null && highlightText!.isNotEmpty ? RichText(text: _buildHighlightedText()) :  Text(
                    title,
                    style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
                  ), // 👈 highlighted text here
                  8.verticalSpace,
                  Text(
                    subtitle,
                    style: AppTextStyleSU.regular14(AppColors.lightWhiteTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
