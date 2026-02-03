import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class PaymentWidget extends StatefulWidget {
  final Map<String, dynamic>? arguments;
  const PaymentWidget({super.key, this.arguments});

  @override
  State<PaymentWidget> createState() => _PaymentWidgetState();
}

class _PaymentWidgetState extends State<PaymentWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Payment",
        iconHeight: 40,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(
              text: TextSpan(
                text: "Select Payment ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: "Option",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
            12.verticalSpace,
            Stack(
              children: [
                Image.asset(
                  ImagePath.paymentImage,
                  height: 102.h,
                  width: double.infinity,
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order Credit Report",
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                          // Text(
                          //   "\$ 19",
                          //   style: AppTextStyleSU.semiBold20(
                          //     AppColors.textWhiteColor,
                          //   ),
                          // ),
                        ],
                      ),
                      16.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: "Only RYPM gives you a",
                          style: AppTextStyleSU.regular14(
                            AppColors.textWhiteColor,
                            textHeight: 1.14,
                          ),
                          children: [
                            TextSpan(
                              text: " Verified Equifax Report",
                              style: AppTextStyleSU.semiBold14(
                                AppColors.textWhiteColor,
                                textHeight: 1.14,
                              ),
                            ),
                            TextSpan(
                              text: " + exclusive legal background check.",
                              style: AppTextStyleSU.regular14(
                                AppColors.textWhiteColor,
                                textHeight: 1.14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            24.verticalSpace,
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  width: 1.5,
                  color: AppColors.fieldBorderColor,
                ),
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
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 12.h),
                    height: 1,
                    width: double.infinity,
                    color: AppColors.fieldBorderColor,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order Report",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "\$19.00",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 12.h),
                    height: 1,
                    width: double.infinity,
                    color: AppColors.fieldBorderColor,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tax (13% HST) ",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                      Text(
                        "\$2.47",
                        style: AppTextStyleSU.regular14(AppColors.primaryText),
                      ),
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 12.h),
                    height: 1,
                    width: double.infinity,
                    color: AppColors.fieldBorderColor,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                      Text(
                        "\$21.47",
                        style: AppTextStyleSU.semiBold14(AppColors.primaryText),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            AppCommonButton(
              height: 50.h,
              width: double.infinity,
              text: "Complete Payment",
              onPressed: () {
                NavigationService.navigateTo(
                  AppRoutes.paymentSuccessWidget,
                  arguments: {"isRoommate": widget.arguments?['isRoommate']},
                );
              },
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}
