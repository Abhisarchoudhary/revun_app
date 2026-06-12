import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_date_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum NoticeType { n8, n11 }

class ChooseNoticeTypeView extends StatefulWidget {
  final Offer offer;

  const ChooseNoticeTypeView({super.key, required this.offer});

  @override
  State<ChooseNoticeTypeView> createState() => _ChooseNoticeTypeViewState();
}

class _ChooseNoticeTypeViewState extends State<ChooseNoticeTypeView> {
  NoticeType? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: "Give Notice"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: "Continue",
            backgroundColor: AppColors.newPrimaryColor,
            isDisabled: _selectedType == null,
            onPressed: () {
              if (_selectedType != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => NoticeDateView(
                          noticeType: _selectedType!,
                          offer: widget.offer,
                        ),
                  ),
                );
              }
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.verticalSpace,
              RichText(
                text: TextSpan(
                  text: "Choose Notice ",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: "Type",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              12.verticalSpace,
              Text(
                "Choose how you want to end your lease. In most cases, you must give at least 60 days' notice before moving out.",
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                  textHeight: 20 / 14,
                ),
              ),
              24.verticalSpace,
              _buildNoticeCard(
                type: NoticeType.n8,
                title: "Standard Notice (Form N8)",
                description:
                    "Use this if you want to move out with the normal legal notice. You must usually give at least 60 days’ notice. Your move-out date will be automatically set to the earliest date allowed by law.",
              ),
              16.verticalSpace,
              _buildNoticeCard(
                type: NoticeType.n11,
                title: "Mutual Agreement (Form N11)",
                description:
                    "Use this if you want to ask for a different move-out date, including an earlier date. This is only valid if your landlord agrees and signs the form too.",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeCard({
    required NoticeType type,
    required String title,
    required String description,
  }) {
    final bool isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.newPrimaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2.w : 1.5.w,
          ),
          color:
              isSelected
                  ? AppColors.newPrimaryColor.withValues(alpha: 0.04)
                  : Colors.white,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.newPrimaryColor,
                  width: isSelected ? 2.w : 1.5.w,
                ),
                color: Colors.white,
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 10.w,
                          height: 10.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.newPrimaryColor,
                          ),
                        ),
                      )
                      : null,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        isSelected
                            ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                            : AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    description,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor,
                      textHeight: 20 / 14,
                    ),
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
