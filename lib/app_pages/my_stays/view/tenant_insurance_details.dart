import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TenantInsuranceDetails extends StatelessWidget {
  TenantInsuranceDetails({super.key});

  final ValueNotifier<bool> showDetails = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Tenant's Insurance"),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            12.verticalSpace,
            AppCommonButton(
              width: double.infinity,
              text: "Proceed to Payment", onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "This will be working after payment gateway Integration",
                  ),
                ),
              );
            },),
            12.verticalSpace,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: StepIndicator(index: 2, totalSteps: 5),
            ),
            42.verticalSpace,
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text("Summary",style: AppTextStyleSU.semiBold24(AppColors.primaryText,textHeight: 32/24),),
            24.verticalSpace,
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.fieldBorderColor),
                borderRadius: BorderRadius.circular(16.r)
              ),
              child: Column(
                spacing: 16,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text("Property Details",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 40/18),)),
                      Container(
                          height: 40.h,
                          width: 40.w,
                          padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 17.h),
                          child: SvgIcon(assetPath: ImagePath.downArrowIcon,height: 6.h,width: 12.w,)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: Text("Tenants Detail",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 40/18),)),
                      Container(
                          height: 40.h,
                          width: 40.w,
                          padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 17.h),
                          child: SvgIcon(assetPath: ImagePath.downArrowIcon,height: 6.h,width: 12.w,)),
                    ],
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            ValueListenableBuilder(valueListenable: showDetails, builder: (context, value, child) {
              return Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                    border: Border.all(color: AppColors.fieldBorderColor),
                    borderRadius: BorderRadius.circular(16.r)
                ),
                child: Column(
                  spacing: 26,
                  children: [
                    InkWell(
                      onTap: () {
                        showDetails.value = !value;
                      },
                      child: Row(
                        children: [
                          Expanded(child: Text("Insurance details",style: value ? AppTextStyleSU.semiBold18(AppColors.primaryText,textHeight: 40/18) : AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 40/18),)),
                          Container(
                              height: 40.h,
                              width: 40.w,
                              decoration: BoxDecoration(
                                color: value ? AppColors.backButtonBorderColor : null,
                                borderRadius: BorderRadius.circular(8)
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 17.h),
                              child: SvgIcon(assetPath: value ? ImagePath.upArrowIcon : ImagePath.downArrowIcon,height: 6.h,width: 12.w,)),
                        ],
                      ),
                    ),
                    if(showDetails.value)
                    Row(
                      children: [
                        Expanded(child: Text("Coverage Amounts",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                        Text("\$10k",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                      ],
                    ),
                    if(showDetails.value)
                    Row(
                      children: [
                        Expanded(child: Text("Personal Liability",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                        Text("\$1M",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                      ],
                    ),
                    if(showDetails.value)
                    Row(
                      children: [
                        Expanded(child: Text("Sewer backup coverage",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                        Text("\$10K",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                      ],
                    ),
                    if(showDetails.value)
                    Row(
                      children: [
                        Expanded(child: Text("Deductible",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                        Text("\$500",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                      ],
                    ),
                    if(showDetails.value)
                    Row(
                      children: [
                        SvgPicture.string('''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22 14.0003L18 10.0003M6.5 25.5003L9.88437 25.1243C10.2979 25.0783 10.5046 25.0553 10.6978 24.9928C10.8693 24.9373 11.0324 24.8589 11.1829 24.7597C11.3525 24.6479 11.4995 24.5008 11.7937 24.2066L25 11.0003C26.1046 9.89573 26.1046 8.10487 25 7.0003C23.8955 5.89573 22.1046 5.89573 21 7.0003L7.79373 20.2066C7.49955 20.5008 7.35246 20.6478 7.24064 20.8174C7.14143 20.9679 7.06301 21.131 7.00751 21.3025C6.94496 21.4957 6.92198 21.7024 6.87604 22.1159L6.5 25.5003Z" stroke="#005CE6" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>'''),
                        4.horizontalSpace,
                        Text("Edit quote",style: AppTextStyleSU.regular18(AppColors.blueSegment,textHeight: 20/16),),
                      ],
                    ),
                  ],
                ),
              );
            },),
            24.verticalSpace,
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.fieldBorderColor),
                borderRadius: BorderRadius.circular(16.r)
              ),
              child: Column(
                spacing: 26,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Monthly Price Breakdown",style: AppTextStyleSU.semiBold18(AppColors.primaryText,textHeight: 40/18),),
                  Row(
                    children: [
                      Expanded(child: Text("Base coverage",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                      Text("\$21.00",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: Text("Sewer backup coverage",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                      Text("\$7.99",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: Text("Tax (13% HST) ",style: AppTextStyleSU.regular18(AppColors.subTextColor,textHeight: 24/18),)),
                      Text("\$1.99",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: Text("Total",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),)),
                      Text("\$28.99",style: AppTextStyleSU.regular18(AppColors.primaryText,textHeight: 24/18),),
                    ],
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
