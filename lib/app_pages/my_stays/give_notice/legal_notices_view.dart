import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/give_notice/legal_notice_detail_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class LegalNoticesView extends StatelessWidget {
  const LegalNoticesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).legalNoticesTitle),
      body: ListView(
        padding: EdgeInsets.only(top: 4.h),
        children: [
          _buildNoticeItem(
            context,
            formCode: "N9",
            title: AppLocalizations.of(context).legalNoticesN9Title,
            status: AppLocalizations.of(context).legalNoticesStatusSent,
            date: "Mar 10, 2026",
            pdfPath: "assets/legal/form_400.pdf",
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeItem(
    BuildContext context, {
    required String formCode,
    required String title,
    required String status,
    required String date,
    required String pdfPath,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LegalNoticeDetailView(
              formCode: formCode,
              pdfPath: pdfPath,
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8.5.r),
              ),
              alignment: Alignment.center,
              child: Text(
                formCode,
                style: AppTextStyleSU.semiBold16(AppColors.primaryText).copyWith(
                  letterSpacing: 0.32,
                ),
              ),
            ),
            16.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Text(
                        status,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor,
                        ).copyWith(letterSpacing: 0.384),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Container(
                          width: 6.w,
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: AppColors.subTextColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Text(
                        date,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor,
                        ).copyWith(letterSpacing: 0.384),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryText,
            ),
          ],
        ),
      ),
    );
  }
}
