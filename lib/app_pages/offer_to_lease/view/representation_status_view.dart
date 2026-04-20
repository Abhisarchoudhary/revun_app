import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class RepresentationStatusView extends StatelessWidget {
  final String userRole;
  final String agentName;
  final String agentCompany;
  final String? agentPhone;
  final String? agentImage;

  const RepresentationStatusView({
    super.key,
    required this.userRole,
    required this.agentName,
    required this.agentCompany,
    this.agentPhone,
    this.agentImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Representation Status",
        iconHeight: 40,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: "Are You Legally ",
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: "Represented",
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        TextSpan(
                          text: "?",
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  _AgentInfoCard(
                    name: agentName,
                    company: agentCompany,
                    phone: agentPhone,
                  ),
                  24.verticalSpace,
                  _buildInfoContent(),
                ],
              ),
            ),
          ),
          _buildBottomSection(context),
        ],
      ),
    );
  }

  Widget _buildInfoContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
            ).copyWith(height: 1.3),
            children: [
              TextSpan(text: 'Select "'),
              TextSpan(
                text: "I Am Represented",
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryText,
                ).copyWith(height: 1.3),
              ),
              TextSpan(
                text:
                    '" only if you have signed a representation agreement with a licensed real estate brokerage for this transaction.',
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Text(
          "If you have not signed any agreement, you may continue without selecting representation.",
          style: AppTextStyleSU.regular14(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        24.verticalSpace,
        Text(
          "Select I Am Represented if:",
          style: AppTextStyleSU.semiBold16(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        8.verticalSpace,
        _BulletPoint(
          text: "you signed a representation agreement with a brokerage",
        ),
        4.verticalSpace,
        _BulletPoint(
          text: "an agent is officially representing you in this lease",
        ),
        24.verticalSpace,
        Text(
          "Select Not Represented if:",
          style: AppTextStyleSU.semiBold16(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        8.verticalSpace,
        _BulletPoint(text: "you have not signed any representation agreement"),
        4.verticalSpace,
        _BulletPoint(
          text: "you only spoke with an agent and did not sign anything",
        ),
        24.verticalSpace,
      ],
    );
  }

  void _showAlreadyRepresentedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: const Color(0x4D3D6195),
      useSafeArea: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Padding(
              padding: EdgeInsets.all(22.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "You Are Already ",
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: "Represented",
                          style: AppTextStyleSU.semiBold20(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ).copyWith(height: 1.3),
                      children: [
                        TextSpan(text: "Because "),
                        TextSpan(
                          text:
                              "you are legally represented by an agent or brokerage",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ).copyWith(height: 1.3),
                        ),
                        TextSpan(
                          text:
                              ", you cannot continue this application directly through us.",
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    "Please ask your agent to complete the application and offer process on your behalf.",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.3),
                  ),
                  16.verticalSpace,
                  Text(
                    "If your agent already started this process, ask them to send you the secure link they received so you can complete your portion and submit your offer for this property.",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.3),
                  ),
                  24.verticalSpace,
                  AppCommonButtonContainer(
                    onPressed: () {
                      Navigator.of(context).pop();
                      NavigationService.navigateTo(
                        AppRoutes.bottomNavigationBarView,
                      );
                    },
                    text: "Explore More Properties",
                    backgroundColor: Colors.transparent,
                    textColor: AppColors.primaryText,
                    borderColor: Colors.transparent,
                    fontStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    borderRadius: BorderRadius.circular(16.r),
                    height: 50.h,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                ).copyWith(height: 1.3),
                children: [
                  TextSpan(text: "If you are represented, your agent must "),
                  TextSpan(
                    text: "prepare and submit the offer on your behalf",
                    style: AppTextStyleSU.semiBold14(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.3),
                  ),
                  TextSpan(text: "."),
                ],
              ),
            ),
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: AppCommonButtonContainer(
                  onPressed: () {
                    _showAlreadyRepresentedDialog(context);
                  },
                  text: "I Am Represented",
                  backgroundColor: Colors.transparent,
                  textColor: AppColors.newPrimaryColor,
                  borderColor: Colors.transparent,
                  fontStyle: AppTextStyleSU.regular16(
                    AppColors.newPrimaryColor,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  height: 50.h,
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: AppCommonButtonContainer(
                  onPressed: () {
                    NavigationService.navigateTo(
                      AppRoutes.offerMoveInSelectionView,
                      arguments: {'userRole': userRole},
                    );
                  },
                  text: "Not Represented",
                  borderRadius: BorderRadius.circular(16.r),
                  height: 50.h,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgentInfoCard extends StatelessWidget {
  final String name;
  final String company;
  final String? phone;

  const _AgentInfoCard({required this.name, required this.company, this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 20.w, 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      child: Row(
        children: [
          Image.asset(ImagePath.person6, width: 64, height: 64),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                ),
                2.verticalSpace,
                Text(
                  company,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
                if (phone != null) ...[
                  2.verticalSpace,
                  Text(
                    phone!,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              ],
            ),
          ),
          Image.asset("assets/images/remax_realty.png", width: 67, height: 32),
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;

  const _BulletPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 6.h, left: 8.w, right: 8.w),
          child: Container(
            width: 5.w,
            height: 5.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryText,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
            ).copyWith(height: 1.3),
          ),
        ),
      ],
    );
  }
}
