import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/api/api_service/account_details.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/source_of_income_selection_page.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/app_dialog_loader.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/models/account_details/account_information_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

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
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          12.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: AppCommonButtonContainer(
              onPressed: () async {
                AccountInfoResponse? data;
                try {
                  AppDialogLoader.show();
                  data = await AccountDetailsService.getAccountInformation();
                } finally {
                  AppDialogLoader.hide();
                }
                print("priceController ==> ${priceController.text}");
                if (data != null) {
                  if (data.data?.sourceOfIncome?.isNotEmpty == true) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => SourceOfIncomeSelectionPage(
                              sourceOfIncomeList:
                                  data?.data?.sourceOfIncome ?? [],
                            ),
                      ),
                    );
                    // NavigationService.navigateTo(AppRoutes.sourceOfIncomeSelectionPage);
                  } else {
                    NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
                  }
                } else {
                  NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
                }

                // NavigationService.navigateTo(AppRoutes.sourceOfIncomeView);
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (context) => const ScheduleSourceOfIncome(),
                //   ),
                // );
              },
              text: "Continue",
              isDisabled: priceController.text.isEmpty,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          10.verticalSpace,
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: StepIndicator(index: 2, totalSteps: 5),
          ),
        ],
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
              ImagePath.moveInDateImage,
              height: 300.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Enter the monthly rent you’d like to offer for this home.",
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
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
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
