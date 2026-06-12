import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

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
                    AppLocalizations.of(context).tourDontMissTitle,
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
                      text: AppLocalizations.of(context).tourConfirmEventBefore,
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
                      text: AppLocalizations.of(context).tourConfirmReminderInfo,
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
