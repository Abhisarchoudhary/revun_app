import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/bottom_navigation_bar_view.dart';
import 'package:revun/app_pages/chat/chat_view.dart';
import 'package:revun/app_pages/add_property/pages/property_dashboard/property_dashboard_page.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/your_tour/your_tour_view.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class ScheduleSuccessDialog extends StatelessWidget {
  final String callImagePath;
  final DateTime selectedDate;

  const ScheduleSuccessDialog({
    super.key,
    required this.callImagePath,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(selectedDate);

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).scheduleSuccessTitle,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryColor,
                textHeight: 24 / 24,
              ),
            ),
            24.verticalSpace,
            Text(
              AppLocalizations.of(context).scheduleSuccessSubtitle,
              textAlign: TextAlign.center,
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryColor,
                textHeight: 20 / 18,
              ),
            ),
            24.verticalSpace,
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.asset(
                callImagePath,
                width: 134.w,
                height: 100.h,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            24.verticalSpace,
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                  textHeight: 20 / 16,
                ),
                children: [
                  TextSpan(
                      text: AppLocalizations.of(context).scheduleSuccessStarting),
                  TextSpan(
                    text: formattedDate,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                      textHeight: 20 / 16,
                    ),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)
                        .scheduleSuccessReminderSuffix,
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const YourTourView(),
                        ),
                      );
                    },
                    child: Container(
                      height: 50.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.of(context).scheduleSuccessEvents,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.primaryColor,
                          textHeight: 18 / 18,
                        ),
                      ),
                    ),
                  ),
                ),
                24.horizontalSpace,
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 50.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.of(context).done,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.primaryColor,
                          textHeight: 18 / 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
