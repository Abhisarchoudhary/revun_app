import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class PendingPaymentPage extends StatefulWidget {
  const PendingPaymentPage({super.key});

  @override
  State<PendingPaymentPage> createState() => _PendingPaymentPageState();
}

class _PendingPaymentPageState extends State<PendingPaymentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Pending Payment"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            8.verticalSpace,
            Text(
              "Selected plan",
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryText,
                textHeight: 1.2,
              ),
            ),
            12.verticalSpace,
            Container(
              height: 102.h,
              width: double.infinity,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage(ImagePath.hireAPro1),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ).blurred(
              blur: 5,
              blurColor: AppColors.primaryText,
              borderRadius: BorderRadius.circular(12.r),
              colorOpacity: 0.3,
              overlay: Container(
                height: 102.h,
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Hire A Pro",
                          style: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                            textHeight: 1.2,
                          ),
                        ),
                        Text(
                          "1 Month’s rent",
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                            textHeight: 1.2,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "Stop losing money with an empty unit!\nLet us help you lease your unit fast and efficiently!",
                      style: AppTextStyleSU.regular14(
                        AppColors.textWhiteColor,
                        textHeight: 16 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.camera,
                          height: 32.h,
                          width: 32.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Photos, Virtual\ntours & CMA",
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  40.horizontalSpace,
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.payOnce,
                          height: 32.h,
                          width: 32.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Pay only once a\ntenant moves in.",
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.newPropertyAssessment,
                          height: 32.h,
                          width: 32.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Fast & efficient\nLeasing",
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  40.horizontalSpace,
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.maximizeIncome,
                          height: 32.h,
                          width: 32.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Maximize your\nrental income.",
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                border: Border.all(
                  color: AppColors.backButtonBorderColor,
                  width: 1.5.w,
                ),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Description",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      Text(
                        "Amount",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                    ],
                  ),
                  13.verticalSpace,
                  Container(
                    height: 1.h,
                    width: double.infinity,
                    color: AppColors.backButtonBorderColor,
                  ),
                  11.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Listing Package",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "1 month Rent",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  Container(
                    height: 1.h,
                    width: double.infinity,
                    color: AppColors.backButtonBorderColor,
                  ),
                  11.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tax (13% HST)",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "13% HST",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ],
                  ),
                  12.verticalSpace,
                  Container(
                    height: 1.h,
                    width: double.infinity,
                    color: AppColors.backButtonBorderColor,
                  ),
                  11.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      Text(
                        "1 month Rent + 13% HST",
                        style: AppTextStyleSU.semiBold18(
                          AppColors.primaryText,
                          textHeight: 14 / 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.backButtonBorderColor,
                  width: 1.5.w,
                ),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  SvgIcon(
                    assetPath: ImagePath.payOnce,
                    height: 32.h,
                    width: 32.w,
                    color: AppColors.primaryText,
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: "Payable ",
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryColor,
                          textHeight: 20 / 16,
                        ),
                        children: [
                          TextSpan(
                            text: "only once a tenant moves in,",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                              textHeight: 20 / 16,
                            ),
                          ),
                          TextSpan(
                            text: " Fees due after successful tenant placement",
                            style: AppTextStyleSU.regular14(
                              AppColors.lightText,
                              textHeight: 20 / 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            8.verticalSpace,
            16.verticalSpace,
            AppCommonButtonContainer(
              text: "Confirm",
              onPressed: () {
                context.read<AddPropertyCubit>().pendingPaymentConfirmClicked();
              },
              borderRadius: BorderRadius.circular(16.r),
            ),
            16.verticalSpace,
            PercentageStepIndicator(
              totalSteps: 6,
              currentStep: 4,
              percentageCompleted: 100,
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
