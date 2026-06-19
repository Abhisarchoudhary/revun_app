import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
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
                if (isN9) _buildN9Body(context, dateStr) else _buildN11Body(context, dateStr),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 42.h,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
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
