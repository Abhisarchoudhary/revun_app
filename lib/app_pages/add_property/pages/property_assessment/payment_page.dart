import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).paymentTitle),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).paymentSelectedPlan,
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
                  image: AssetImage(ImagePath.pro),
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
                          AppLocalizations.of(context).paymentHireAPro,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                            textHeight: 1.2,
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            text: AppLocalizations.of(context).paymentForPrefix,
                            style: AppTextStyleSU.regular16(
                              AppColors.textWhiteColor,
                              textHeight: 22 / 16,
                            ),
                            children: [
                              TextSpan(
                                text: "\$ 149",
                                style: AppTextStyleSU.semiBold20(
                                  AppColors.textWhiteColor,
                                  textHeight: 22 / 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      AppLocalizations.of(context).paymentHireAProDescription,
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
                          height: 24.h,
                          width: 24.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).paymentFeatureProfessionalPhotos,
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.marketAnalysis,
                          height: 24.h,
                          width: 24.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).paymentFeatureComparativeMarketAnalysis,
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
                          assetPath: ImagePath.mobileCamera,
                          height: 24.h,
                          width: 24.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).paymentFeatureVirtualTour,
                          style: AppTextStyleSU.regular14(
                            AppColors.primaryText,
                            textHeight: 16 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        SvgIcon(
                          assetPath: ImagePath.newPropertyAssessment,
                          height: 24.h,
                          width: 24.w,
                          color: AppColors.primaryText,
                        ),
                        8.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).paymentFeaturePropertyAssessment,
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
                        AppLocalizations.of(context).paymentDescription,
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      Text(
                        AppLocalizations.of(context).paymentAmount,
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
                        AppLocalizations.of(context).paymentRowPropertyAssessment,
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "\$149.00",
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
                        AppLocalizations.of(context).paymentTaxHst,
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "\$19.37",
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
                        AppLocalizations.of(context).paymentTotal,
                        style: AppTextStyleSU.bold14(AppColors.primaryText),
                      ),
                      Text(
                        "\$168.37",
                        style: AppTextStyleSU.bold14(AppColors.primaryText),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            16.verticalSpace,
            AppCommonButtonContainer(
              text: AppLocalizations.of(context).paymentMakePayment,
              onPressed: () {
                context.read<AddPropertyCubit>().payForPropertyAssessment(
                  context,
                );
              },
              borderRadius: BorderRadius.circular(16.r),
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
