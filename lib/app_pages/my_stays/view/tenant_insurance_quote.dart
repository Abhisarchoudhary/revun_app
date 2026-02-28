import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/my_stays/view/optional_add-ons_screen.dart';
import 'package:rypm_app/app_pages/properties/widgets/counter_section_widget.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TenantInsuranceQuote extends StatefulWidget {
  const TenantInsuranceQuote({super.key});

  @override
  State<TenantInsuranceQuote> createState() => _TenantInsuranceQuoteState();
}

class _TenantInsuranceQuoteState extends State<TenantInsuranceQuote> {

  List<String> coverageAmounts = [
    "10000","15000","20000","25000","30000","35000", "40000"
  ];
  final ValueNotifier<int> counterValue = ValueNotifier<int>(0);

  PageController _pageController = PageController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Tenant's Insurance",),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          24.verticalSpace,
          Image.asset(ImagePath.insuranceImage,height: 200.h,),
          24.verticalSpace,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: RichText(text: TextSpan(
              text: "Your Insurance ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              children: [
                TextSpan(
                  text: "Quote",
                  style: AppTextStyleSU.semiBold24(AppColors.blueSegment)
                )
              ]
            ),
            ),
          ),
          24.verticalSpace,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: PageView(
                physics: NeverScrollableScrollPhysics(),
                controller: _pageController,
                children: [
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SvgIcon(assetPath: ImagePath.leaseInfoIcon,height: 32,width: 32,),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Coverage Amounts",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                                8.verticalSpace,
                                Text("Covers furniture, electronics, clothing, and other personal items.",style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),)
                              ],
                            ),
                          )
                        ],
                      ),
                      20.verticalSpace,
                      ValueListenableBuilder<int>(
                        valueListenable: counterValue,
                        builder: (context, currentValue, _) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Minus Button
                              _buildCounterButton(
                                iconPath: currentValue <= 0
                                    ? ImagePath.disabledMinusIcon
                                    : ImagePath.minusIcon,
                                onTap: currentValue <= 0
                                    ? null
                                    : () {
                                  if (currentValue > 1) {
                                    counterValue.value = currentValue - 1;
                                  } else {
                                    counterValue.value = 0; // Back to "All"
                                  }
                                },
                              ),

                              // Display Value
                              Expanded(
                                child: Container(
                                  height: 40.h,
                                  alignment: Alignment.center,
                                  child: Text(
                                    // "\$${currentValue.toString().padLeft(
                                    //     2, '0')}",
                                    "\$${NumberFormat("#,###").format(counterValue.value)}",
                                    style: AppTextStyleSU.regular16(
                                        AppColors.primaryText),
                                  ),
                                ),
                              ),

                              // Plus Button
                              _buildCounterButton(
                                iconPath: ImagePath.plusIcon,
                                onTap: () {
                                  if (currentValue == 0) {
                                    counterValue.value = 1; // All → 01
                                  } else {
                                    counterValue.value = currentValue + 1;
                                  }
                                },
                              ),
                            ],
                          );
                        },
                      ),
                      12.verticalSpace,
                      SizedBox(
                        height: 56.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: coverageAmounts.length,
                          shrinkWrap: true,
                          separatorBuilder: (context, index) => 15.horizontalSpace,
                          itemBuilder: (context, index) {
                            return ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse(coverageAmounts[index]);
                              },
                              child: Container(
                                width: 90.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == coverageAmounts[index] ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice(coverageAmounts[index]),style: value.toString() == coverageAmounts[index] ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),);
                        },),
                      )
                    ],
                  ),
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SvgIcon(assetPath: ImagePath.leaseInfoIcon,height: 32,width: 32,),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Personal Liability",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                                8.verticalSpace,
                                Text("Protects you if someone is injured in your rental or if you damage someone else's property.",style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),)
                              ],
                            ),
                          )
                        ],
                      ),
                      26.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("1000000");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "1000000" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("1000000"),style: value.toString() == "1000000" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                          15.horizontalSpace,
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("2000000");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "2000000" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("2000000"),style: value.toString() == "2000000" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SvgIcon(assetPath: ImagePath.leaseInfoIcon,height: 32,width: 32,),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Deductible",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                                8.verticalSpace,
                                Text("Amount you pay out-of-pocket before coverage kicks in. Higher deductible = lower monthly cost.",style: AppTextStyleSU.regular16(AppColors.subTextColor,textHeight: 20/16),)
                              ],
                            ),
                          )
                        ],
                      ),
                      26.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("250");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "250" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("250"),style: value.toString() == "250" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                          15.horizontalSpace,
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("500");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "500" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("500"),style: value.toString() == "500" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                        ],
                      ),
                      12.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("1000");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "1000" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("1000"),style: value.toString() == "1000" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                          15.horizontalSpace,
                          Expanded(
                            child: ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) => InkWell(
                              onTap: () {
                                counterValue.value = int.parse("2500");
                              },
                              child: Container(
                                height: 56.w,
                                alignment: AlignmentGeometry.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: value.toString() == "2500" ? Border.all(color: AppColors.primaryColor,width: 2) : Border.all(color: AppColors.fieldBorderColor,width: 1.5)
                                ),
                                child: Text(formatPrice("2500"),style: value.toString() == "2500" ? AppTextStyleSU.semiBold18(AppColors.primaryText) : AppTextStyleSU.regular18(AppColors.subTextColor),),
                              ),
                            ),),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder(valueListenable: counterValue, builder: (context, value, child) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: RichText(text: TextSpan(
                        text: "\$28.48",
                        style: AppTextStyleSU.semiBold40(AppColors.primaryText,textHeight: 50/40),
                        children: [
                          TextSpan(text: "/ month",style: AppTextStyleSU.regular14(AppColors.primaryText)),
                        ]
                    )),
                  ),
                  Expanded(
                    flex: 2,
                    child: AppCommonButton(
                      isDisabled: counterValue.value == 0,
                      text: "Next", onPressed: () {
                      final int currentIndex = _pageController.page?.round() ?? 0;
                      final int lastIndex = 2;
                      if (currentIndex == lastIndex) {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(builder: (_) => OptionalAddonsScreen()),
                        // );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => OptionalAddonsScreen()),
                        );
                      } else {
                        _pageController.nextPage(duration: Duration(milliseconds: 10), curve: Curves.bounceIn);
                        counterValue.value = 0;
                      }
                    },),
                  )
                ],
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
    );
  }

  Widget _buildCounterButton({
    required String iconPath,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: SvgIcon(
          assetPath: iconPath,
          width: 40.w,
          height: 40.h,
        ),
      ),
    );
  }
}
