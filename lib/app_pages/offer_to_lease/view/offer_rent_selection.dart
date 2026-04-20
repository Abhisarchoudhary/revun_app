import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/offer_to_lease/view/offer_prepaid_months.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';

class OfferRentSelection extends StatefulWidget {
  const OfferRentSelection({super.key});

  @override
  State<OfferRentSelection> createState() => _OfferRentSelectionState();
}

class _OfferRentSelectionState extends State<OfferRentSelection> {
  TextEditingController priceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: "Offer to lease",
        iconHeight: 40,
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: AppCommonButtonContainer(
                onPressed: () async {
                  // AccountInfoResponse? data;
                  // try {
                  //   AppDialogLoader.show();
                  //   data = await AccountDetailsService.getAccountInformation();
                  // } finally {
                  //   AppDialogLoader.hide();
                  // }
                  // if (data != null &&
                  //     data.data?.sourceOfIncome?.isNotEmpty == true) {
                  //   Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //       builder:
                  //           (context) => SourceOfIncomeSelectionPage(
                  //             sourceOfIncomeList:
                  //                 data?.data?.sourceOfIncome ?? [],
                  //           ),
                  //     ),
                  //   );
                  // } else {
                  //   NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
                  // }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OfferPrepaidMonths(),
                    ),
                  );
                },
                text: "Confirm",
                isDisabled: priceController.text.isEmpty,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: RichText(
                text: TextSpan(
                  text: "Make your",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: " offer!",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Image.asset(
              "assets/images/make_your_offer.png",
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Enter the monthly rent you'd like to offer for this home.",
                style: AppTextStyleSU.semiBold18(
                  AppColors.primaryText,
                  textHeight: 22 / 18,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: MyAccountTextField(
                labelTextSize: 16,
                labelWidget: Text(
                  "Recent offer range for similar units: \nCA \$1,600–\$1,750.",
                  style: AppTextStyleSU.regular16(
                    AppColors.secondaryText,
                    textHeight: 22 / 16,
                  ),
                ),
                // labelText: "Recent offer range for similar units: \nCA \$1,600–\$1,750.",
                labelSpace: 16.verticalSpace,
                hintText: "\$1,650",
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  DollarThousandFormatter(),
                ],
                prefixIcon: SizedBox(
                  height: 24.h,
                  width: 40.w,
                  child: Center(
                    child: Text(
                      "CA",
                      style: AppTextStyleSU.regular18(AppColors.subTextColor),
                    ),
                  ),
                ),
                suffixIcon: SizedBox(
                  height: 24.h,
                  width: 120.w,
                  child: Center(
                    child: Text(
                      "Asking Price",
                      style: AppTextStyleSU.regular16(
                        AppColors.activeBorderColor,
                      ),
                    ),
                  ),
                ),
                onChanged: (value) => setState(() {}),
                controller: priceController,
              ),
            ),
            // Spacer(),
          ],
        ),
      ),
    );
  }
}
