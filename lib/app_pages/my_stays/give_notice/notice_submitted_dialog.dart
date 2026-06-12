import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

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
                    AppLocalizations.of(context).noticeSubmittedTitle,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    textAlign: TextAlign.center,
                  ),
                ),
                24.verticalSpace,
                if (isN9)
                  _buildN9Body(context, dateStr)
                else
                  _buildN11Body(context, dateStr),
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
                      AppLocalizations.of(context).done,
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

  static Widget _buildN9Body(BuildContext context, String dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
            ).copyWith(height: 20 / 16),
            children: [
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN9Intro,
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
          AppLocalizations.of(context).noticeSubmittedN9Review,
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
          ).copyWith(height: 20 / 16),
        ),
      ],
    );
  }

  static Widget _buildN11Body(BuildContext context, String dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
            ).copyWith(height: 20 / 16),
            children: [
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11Intro,
              ),
              TextSpan(
                text: dateStr,
                style: AppTextStyleSU.semiBold16(
                  AppColors.primaryText,
                ).copyWith(height: 20 / 16),
              ),
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11IntroEnd,
              ),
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
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11NotePrefix,
              ),
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11NotFinalized,
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor,
                ).copyWith(height: 20 / 16),
              ),
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11NoteMiddle,
              ),
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11Notify,
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor,
                ).copyWith(height: 20 / 16),
              ),
              TextSpan(
                text: AppLocalizations.of(context).noticeSubmittedN11NoteSuffix,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
