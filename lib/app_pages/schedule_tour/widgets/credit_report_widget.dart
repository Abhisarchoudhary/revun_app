import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/roomates/screens/roommate_source_of_income_page.dart';
import 'package:rypm_app/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class CreditReportWidget extends StatefulWidget {
  final Map<String, dynamic>? arguments;
  CreditReportWidget({super.key, this.arguments});

  @override
  State<CreditReportWidget> createState() => _CreditReportWidgetState();
}

class _CreditReportWidgetState extends State<CreditReportWidget> {
  final List<Map<String, dynamic>> detailsList = [
    {
      "image": ImagePath.equifaxScoreIcon,
      "title": "Equifax Score",
      "subTitle": "Verified, not estimate",
    },
    {
      "image": ImagePath.legalCheckIcon,
      "title": "Legal Check",
      "subTitle": "Evictions & courts",
    },
    {
      "image": ImagePath.topChoiceIcon,
      "title": "Top Choice",
      "subTitle": "Trusted by landlords",
    },
    {
      "image": ImagePath.reusableIcon,
      "title": "Reusable",
      "subTitle": "Share anywhere",
    },
    {
      "image": ImagePath.rypmBottomIcon,
      "title": "RYPM Perks",
      "subTitle": "Protection & financing.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText:
            widget.arguments?['isRoommate'] == true
                ? "Roommate Profile"
                : "Credit report",
        iconHeight: 40,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          16.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: RichText(
              text: TextSpan(
                text: "Get Pre-",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text:
                    widget.arguments?['isRoommate'] == true
                        ? " Roommate!"
                        : "Approved!",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
          ),
          16.verticalSpace,
          Stack(
            children: [
              Image.asset(
                ImagePath.creditReportImage,
                height: 288.h,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                bottom: 18.h,
                right: 16.w,

                // width: MediaQuery.of(context).size.width,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: ShapeDecoration(
                        color: AppColors.primaryText.withOpacity(.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text("\$19 • One time Fee",style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                16.verticalSpace,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      ImagePath.equifaxScoreIcon,
                      color: AppColors.primaryText,
                      height: 32,
                      width: 32,
                    ),
                    8.horizontalSpace,
                    Text(
                      "TransUnion Credit Score",
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      ImagePath.legalCheckIcon,
                      color: AppColors.primaryText,
                      height: 32.h,
                      width: 32.w,
                    ),
                    8.horizontalSpace,
                    Text(
                      "Legal Screening",
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      ImagePath.reusableIcon,
                      color: AppColors.primaryText,
                      height: 32.h,
                      width: 32.w,
                    ),
                    8.horizontalSpace,
                    Text(
                      "Reusable Report",
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      ImagePath.rypmBottomIcon,
                      color: AppColors.primaryText,
                      height: 32.h,
                      width: 32.w,
                    ),
                    8.horizontalSpace,
                    Text(
                      "Exclusive RYPM Perks",
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                24.verticalSpace,
                Text("Get rental guarantee, unlock financing options, and get pre-approved to make your renting experience faster and smoother.",style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),),
              ],
            ),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                AppCommonOutlineButton(
                  borderRadius: BorderRadius.circular(16.r),
                  text: "Skip",
                  onPressed: () {
                    if (widget.arguments?['isRoommate'] == true) {
                      NavigationService.goBack;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => RoommateSourceOfIncomePage(
                            isEdit: false,
                            showPopUp: true,
                          ),
                        ),
                      );
                      // Navigator.of(context).pushNamed(
                      //   AppRoutes.roommateSourceOfIncomeView,
                      //   arguments: {"showPopUp": true},
                      // );
                    } else {
                      NavigationService.goBack;
                      context.read<ScheduleTourCubit>().continueToNextStep3(
                        false,
                      );
                    }
                  },
                ),
                16.horizontalSpace,
                Expanded(
                  child: AppCommonButton(
                    text: "Order Now!",
                    onPressed: () {
                      NavigationService.navigateTo(
                        AppRoutes.paymentWidget,
                        arguments: {
                          "isRoommate": widget.arguments?['isRoommate'],
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: StepIndicator(index: 2, totalSteps: 4),
          ),
          32.verticalSpace,
        ],
      ),
    );
  }
}
