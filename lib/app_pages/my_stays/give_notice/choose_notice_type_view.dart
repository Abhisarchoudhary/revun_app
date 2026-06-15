import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_date_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

enum NoticeType { n9, n11 }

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
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).chooseNoticeTypeTitle,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: AppLocalizations.of(context).continueButton,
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
                  text: AppLocalizations.of(context).chooseNoticeTypeHeading,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text:
                          AppLocalizations.of(
                            context,
                          ).chooseNoticeTypeHeadingHighlight,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              12.verticalSpace,
              Text(
                AppLocalizations.of(context).chooseNoticeTypeSubtitle,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                  textHeight: 20 / 14,
                ),
              ),
              24.verticalSpace,
              _buildNoticeCard(
                type: NoticeType.n9,
                title: AppLocalizations.of(context).chooseNoticeTypeN9Title,
                description:
                    AppLocalizations.of(context).chooseNoticeTypeN9Description,
              ),
              16.verticalSpace,
              _buildNoticeCard(
                type: NoticeType.n11,
                title: AppLocalizations.of(context).chooseNoticeTypeN11Title,
                description:
                    AppLocalizations.of(context).chooseNoticeTypeN11Description,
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
