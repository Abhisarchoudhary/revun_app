import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class DonnotMissTourWidget extends StatelessWidget {
  const DonnotMissTourWidget({super.key, required this.date});
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Don’t miss your Tour",
                    style: AppTextStyleSU.semiBold20(
                      AppColors.primaryText,
                      textHeight: 24 / 20,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      NavigationService.goBack;
                    },
                    child: SvgIcon(
                      assetPath: ImagePath.closeGreyIcon,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ],
              ),
              40.verticalSpace,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "You’ll need to confirm the event after",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                    ),
                    TextSpan(
                      text: DateFormat(
                        " EEEE, MMM d 'at' h:mm a ",
                      ).format(date!.subtract(Duration(days: 1))),
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryColor,
                        textHeight: 24 / 16,
                      ),
                    ),
                    TextSpan(
                      text:
                          "or your booking will be automatically canceled.\n\nWe’ll send you reminders via push notification and text (based on your settings). Just tap the link or confirm in the app to confirm your tour!",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 24 / 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
