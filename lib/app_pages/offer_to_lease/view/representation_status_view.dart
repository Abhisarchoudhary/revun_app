import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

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
        titleText: AppLocalizations.of(context).representationStatusAppBarTitle,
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
                      text: AppLocalizations.of(
                        context,
                      ).representationStatusTitlePrefix,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusTitleRepresented,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusTitleQuestionMark,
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
                  _buildInfoContent(context),
                ],
              ),
            ),
          ),
          _buildBottomSection(context),
        ],
      ),
    );
  }

  Widget _buildInfoContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
            ).copyWith(height: 1.3),
            children: [
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).representationStatusSelectPrefix,
              ),
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).representationStatusIAmRepresentedLabel,
                style: AppTextStyleSU.semiBold14(
                  AppColors.primaryText,
                ).copyWith(height: 1.3),
              ),
              TextSpan(
                text: AppLocalizations.of(
                  context,
                ).representationStatusSelectSuffix,
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).representationStatusNoAgreementNotice,
          style: AppTextStyleSU.regular14(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(context).representationStatusSelectRepresentedIf,
          style: AppTextStyleSU.semiBold16(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        8.verticalSpace,
        _BulletPoint(
          text: AppLocalizations.of(
            context,
          ).representationStatusRepresentedBullet1,
        ),
        4.verticalSpace,
        _BulletPoint(
          text: AppLocalizations.of(
            context,
          ).representationStatusRepresentedBullet2,
        ),
        24.verticalSpace,
        Text(
          AppLocalizations.of(
            context,
          ).representationStatusSelectNotRepresentedIf,
          style: AppTextStyleSU.semiBold16(
            AppColors.primaryText,
          ).copyWith(height: 1.3),
        ),
        8.verticalSpace,
        _BulletPoint(
          text: AppLocalizations.of(
            context,
          ).representationStatusNotRepresentedBullet1,
        ),
        4.verticalSpace,
        _BulletPoint(
          text: AppLocalizations.of(
            context,
          ).representationStatusNotRepresentedBullet2,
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
                      text: AppLocalizations.of(
                        context,
                      ).representationStatusAlreadyRepresentedTitlePrefix,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusAlreadyRepresentedTitleRepresented,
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
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusAlreadyRepresentedBecause,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusAlreadyRepresentedLegallyRepresented,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ).copyWith(height: 1.3),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).representationStatusAlreadyRepresentedCannotContinue,
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).representationStatusAlreadyRepresentedAskAgent,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                    ).copyWith(height: 1.3),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(
                      context,
                    ).representationStatusAlreadyRepresentedSecureLink,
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
                    text: AppLocalizations.of(
                      context,
                    ).representationStatusExploreMoreProperties,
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
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).representationStatusFooterPrefix,
                  ),
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).representationStatusFooterPrepareSubmit,
                    style: AppTextStyleSU.semiBold14(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.3),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).representationStatusFooterPeriod,
                  ),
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
                  text: AppLocalizations.of(
                    context,
                  ).representationStatusIAmRepresentedButton,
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
                  text: AppLocalizations.of(
                    context,
                  ).representationStatusNotRepresentedButton,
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
