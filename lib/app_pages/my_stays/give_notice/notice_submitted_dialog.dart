import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/my_stays/current_stay_view.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class NoticeSubmittedDialog {
  NoticeSubmittedDialog._();

  static void show(
    BuildContext context, {
    required NoticeType noticeType,
    required DateTime terminationDate,
  }) {
    final dateStr = DateFormat('MMMM dd, yyyy').format(terminationDate);
    final isN9 = noticeType == NoticeType.n9;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 315.w,
                  child: Text(
                    "Notice Submitted",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                ),
                24.verticalSpace,
                if (isN9) _buildN9Body(dateStr) else _buildN11Body(dateStr),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 42.h,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        CurrentStayView.route(
                          Offer(
                            id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                            createdAt: DateTime.parse(
                              "2026-01-16T13:06:41.298Z",
                            ),
                            moveInDate: DateTime.parse(
                              "2026-01-16T13:06:41.298Z",
                            ),
                            expiresIn: "August 15, 2026",
                            status:
                                OfferStatus.noticeGiven.getFormattedStatus(),
                            agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                            propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                            offerAmount: 1650,
                            property: Property(
                              id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                              name: "422 Cherry Street, Toronto, ON M5A 4T3",
                              address: "422 Cherry Street, Toronto, ON M5A 4T3",
                              latitude: "43.6494",
                              longitude: "-79.3551",
                              thumbnailImage:
                                  "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
                              city: "Toronto",
                              isTaskScheduled: false,
                            ),
                          ),
                        ),
                        (route) => route.settings.name == AppRoutes.myStaysView,
                      );
                    },
                    child: Text(
                      "Done",
                      style: AppTextStyleSU.semiBold16(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildN9Body(String dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
            ).copyWith(height: 20 / 16),
            children: [
              const TextSpan(
                text:
                    "Your Form N9 has been sent to the property owner. Your official tenancy termination date is set for ",
              ),
              TextSpan(
                text: dateStr,
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryText,
                ).copyWith(height: 20 / 16),
              ),
              const TextSpan(text: "."),
            ],
          ),
        ),
        16.verticalSpace,
        Text(
          "You can review your notice details and move-out instructions anytime in Revun.",
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
          ).copyWith(height: 20 / 16),
        ),
      ],
    );
  }

  static Widget _buildN11Body(String dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
            ).copyWith(height: 20 / 16),
            children: [
              const TextSpan(
                text: "Your Form N11 request for an early move-out on ",
              ),
              TextSpan(
                text: dateStr,
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryText,
                ).copyWith(height: 20 / 16),
              ),
              const TextSpan(text: ", has been submitted."),
            ],
          ),
        ),
        16.verticalSpace,
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor,
            ).copyWith(height: 20 / 16),
            children: [
              const TextSpan(text: "Note: This date is "),
              TextSpan(
                text: "not finalized",
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor,
                ).copyWith(height: 20 / 16),
              ),
              const TextSpan(
                text:
                    " until the owner reviews and signs the agreement. We will ",
              ),
              TextSpan(
                text: "notify",
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor,
                ).copyWith(height: 20 / 16),
              ),
              const TextSpan(text: " you as soon as they respond."),
            ],
          ),
        ),
      ],
    );
  }
}
