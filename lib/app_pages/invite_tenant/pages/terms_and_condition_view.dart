  import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/image_path.dart';
import '../../../utils/svg_icon.dart';

class TermAndConditionArgs {
  final VoidCallback onAgreed;
  final Widget? percentageStepIndicator;
  TermAndConditionArgs({required this.onAgreed, this.percentageStepIndicator});
}

class TermsAndConditionView extends StatefulWidget {
  const TermsAndConditionView({super.key, this.args});
  final TermAndConditionArgs? args;

  @override
  State<TermsAndConditionView> createState() => _TermsAndConditionViewState();
}

class _TermsAndConditionViewState extends State<TermsAndConditionView> {
  bool toggleAgreement = false;
  bool isShowMore = false;
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool("FromOfferToLease", true);
        Navigator.pop(context);
        return true;
      },

      child: Scaffold(
        appBar: CommonAppbar(
          titleWidget: Text(
            AppLocalizations.of(context).inviteTenantTermsTitle,
            style: AppTextStyleSU.semiBold16(AppColors.primaryText),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: InkWell(
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool("FromOfferToLease", true);
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 40.h,
                width: 40.w,
                child: Center(
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              16.verticalSpace,
              Container(
                // height: 450.h,
                decoration: BoxDecoration(
                  border:
                      isShowMore ? null : Border.all(color: AppColors.fieldBorderColor),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.h),
                          // decoration: BoxDecoration(
                          //   border: Border.all(
                          //     color: AppColors.disableButtonColor,
                          //   ),
                          //   borderRadius: BorderRadius.circular(16.r),
                          // ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).inviteTenantTermsSection1Title,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              16.verticalSpace,
                              Text(
                                AppLocalizations.of(context).inviteTenantTermsSection1Body,
                                style: AppTextStyleSU.regular15(
                                  AppColors.primaryText,
                                  textHeight: 20 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        16.verticalSpace,
                        Container(
                          padding: EdgeInsets.all(16.h),
                          // decoration: BoxDecoration(
                          //   border: Border.all(
                          //     color: AppColors.disableButtonColor,
                          //   ),
                          //   borderRadius: BorderRadius.circular(16.r),
                          // ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).inviteTenantTermsSection2Title,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              16.verticalSpace,

                              !isShowMore
                                  ? Text(
                                    AppLocalizations.of(context).inviteTenantTermsSection2BodyShort,
                                    style: AppTextStyleSU.regular15(
                                      AppColors.primaryText,
                                      textHeight: 1.3,
                                    ),
                                  )
                                  : Text(
                                    AppLocalizations.of(context).inviteTenantTermsSection2BodyFull,
                                    style: AppTextStyleSU.regular15(
                                      AppColors.primaryText,
                                      textHeight: 1.3,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(16.h),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection3Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                    textHeight: 1.25,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection3Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(16.h),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection4Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection4Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsObligationsLabel,
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsObligationsIntro,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.2,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsObligations1Day,
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                multiTextWidget([
                                  AppLocalizations.of(context).inviteTenantTermsObligation1DayItem1,
                                  AppLocalizations.of(context).inviteTenantTermsObligation1DayItem2,
                                ]),
                                // 8.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsObligations3Days,
                                  style: AppTextStyleSU.semiBold15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "1. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(context).inviteTenantTermsObligation3DaysItem1,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),

                                      TextSpan(
                                        text: "2. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(context).inviteTenantTermsObligation3DaysItem2,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "3. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(context).inviteTenantTermsObligation3DaysItem3,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                6.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsMyDetails,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "4. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(context).inviteTenantTermsProofOf,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(context).inviteTenantTermsTenantInsurance,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(context).inviteTenantTermsOnLeasedPremises,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "5. ",
                                        style: AppTextStyleSU.semiBold15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            AppLocalizations.of(context).inviteTenantTermsUtilityTransfers,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(context).inviteTenantTermsMaterialBreach,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryColor,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalizations.of(context).inviteTenantTermsOfThisAgreement,
                                        style: AppTextStyleSU.regular15(
                                          AppColors.primaryText,
                                          textHeight: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                6.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsMaterialBreachTitle,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                6.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsMaterialBreachIntro,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                multiTextWidget([
                                  AppLocalizations.of(context).inviteTenantTermsBreachItem1,
                                  AppLocalizations.of(context).inviteTenantTermsBreachItem2,
                                  AppLocalizations.of(context).inviteTenantTermsBreachItem3,
                                ]),
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsConsequencesTitle,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                  ),
                                ),
                                6.verticalSpace,
                                multiTextWidget([
                                  AppLocalizations.of(context).inviteTenantTermsConsequenceItem1,
                                  AppLocalizations.of(context).inviteTenantTermsConsequenceItem2,
                                  AppLocalizations.of(context).inviteTenantTermsConsequenceItem3,
                                ]),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection5Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection5Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection6Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection6Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection7Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection7Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection8Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection8Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection9Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection9Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),

                        Visibility(
                          visible: isShowMore,
                          child: Container(
                            padding: EdgeInsets.all(14.w),
                            margin: EdgeInsets.only(top: 24.h),
                            // decoration: BoxDecoration(
                            //   border: Border.all(
                            //     color: AppColors.disableButtonColor,
                            //   ),
                            //   borderRadius: BorderRadius.circular(16.r),
                            // ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection10Title,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                16.verticalSpace,
                                Text(
                                  AppLocalizations.of(context).inviteTenantTermsSection10Body,
                                  style: AppTextStyleSU.regular15(
                                    AppColors.primaryText,
                                    textHeight: 1.3,
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Faded overlay
                    Visibility(
                      visible: !isShowMore,
                      child: Positioned(
                        bottom: 0,
                        left: 1,
                        right: 1,
                        child: Container(
                          height: 48.h,
                          width: double.infinity,
                          color: Colors.white,
                          // decoration: BoxDecoration(
                          //   borderRadius: const BorderRadius.vertical(
                          //     bottom: Radius.circular(16),
                          //   ),
                          //   gradient: LinearGradient(
                          //     begin: Alignment.topCenter,
                          //     end: Alignment.bottomCenter,
                          //     colors: [
                          //       Colors.white.withOpacity(0.0),
                          //       Colors.white.withOpacity(0.9),
                          //       Colors.white.withOpacity(0.9),
                          //       Colors.white,
                          //     ],
                          //   ),
                          // ),
                          alignment: Alignment.bottomCenter,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                isShowMore = true;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                AppLocalizations.of(context).inviteTenantTermsShowMore,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              32.verticalSpace,
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: 24.h,
            top: 8.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: Checkbox(
                      value: toggleAgreement,
                      activeColor: AppColors.primaryColor,
                      checkColor: Colors.white,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) {
                        setState(() {
                          toggleAgreement = value ?? false;
                        });
                      },
                    ),
                  ),
                  // 8.horizontalSpace,
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: AppLocalizations.of(context).inviteTenantTermsAgreementPart1,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryText,
                              textHeight: 20 / 14,
                            ),
                          ),
                          TextSpan(
                            text: AppLocalizations.of(context).inviteTenantTermsAgreementPart2,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.primaryText,
                              textHeight: 20 / 14,
                            ),
                          ),
                          TextSpan(
                            text: AppLocalizations.of(context).inviteTenantTermsAgreementPart3,
                            style: AppTextStyleSU.regular14(
                              AppColors.primaryColor,
                              textHeight: 20 / 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              24.verticalSpace,
              AppCommonButton(
                isDisabled: !toggleAgreement,
                width: double.infinity,
                text: AppLocalizations.of(context).inviteTenantTermsAgreeAndContinue,
                onPressed: () {
                  if (widget.args?.onAgreed != null) {
                    widget.args?.onAgreed();
                    return;
                  }
                  if (toggleAgreement) {
                    NavigationService.navigateTo(AppRoutes.tokenAmountView);
                  }
                },
              ),
              16.verticalSpace,
              widget.args?.percentageStepIndicator ??
                  PercentageStepIndicator(
                    totalSteps: 5,
                    currentStep: 4,
                    percentageCompleted: 100,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget multiTextWidget(List<String> texts) {
    return RichText(
      text: TextSpan(
        children:
            texts.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              return TextSpan(
                children: [
                  TextSpan(
                    text: '${index + 1}. ', // 1-based index
                    style: AppTextStyleSU.semiBold15(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                  TextSpan(
                    text: '$text\n', // Add line break after each item
                    style: AppTextStyleSU.regular15(
                      AppColors.primaryText,
                      textHeight: 1.3,
                    ),
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }
}
