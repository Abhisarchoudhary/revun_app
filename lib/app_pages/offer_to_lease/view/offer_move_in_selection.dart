import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class OfferMoveInSelection extends StatefulWidget {
  const OfferMoveInSelection({super.key});

  @override
  State<OfferMoveInSelection> createState() => _OfferMoveInSelectionState();
}

class _OfferMoveInSelectionState extends State<OfferMoveInSelection> {
  DateTime? preferredMoveInDate;
  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.reserveOnboardingSeen,
      pages: _reserveOnboardingPages(),
      child: Scaffold(
        appBar: AppBarCommon(
          assetPath: ImagePath.backThemeIcon,
          titleText: "Offer to lease",
          iconHeight: 40,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: RichText(
                text: TextSpan(
                  text: "Reserve your new",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: " Home!",
                      style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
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
            32.verticalSpace,
            Padding(
              padding: EdgeInsets.all(16),
              child: MyAccountTextField(
                labelTextSize: 16,
                labelWidget: Text(
                  "Choose your move-in date.",
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                labelText: "Choose your move-in date.",
                labelSpace: 16.verticalSpace,
                readOnly: true,
                hintText: "Choose date",
                // hasError: moveInDateError != null &&
                //     state.moveInDateError!.isError == true,
                suffixIcon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: SvgPicture.asset(
                    // ImagePath.calenderIcon,
                    "assets/svg_icons/rented_calender.svg",
                    fit: BoxFit.contain,
                    height: 24,
                    width: 24,
                  ),
                ),
                // suffixIcon: SizedBox(
                //   height: 16.h,
                //   width: 16.w,
                //   child: Icon(Icons.keyboard_arrow_down),
                // ),
                onTap: () {
                  showCustomDatePicker(
                    context: context,
                    initialDate: DateTime(
                      DateTime.now().year,
                      DateTime.now().month + 1,
                      1,
                    ),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 30)),
                  ).then((value) {
                    if (value != null) {
                      setState(() {
                        preferredMoveInDate = value;
                      });
                    }
                  });
                },
                controller: TextEditingController(
                  text:
                      preferredMoveInDate != null
                          ? DateFormat(
                            'EEE, MMM, d yyyy',
                          ).format(preferredMoveInDate!)
                          : '',
                ),
              ),
            ),
            Spacer(),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: AppCommonButtonContainer(
                onPressed: () async {
                  NavigationService.navigateTo(
                    AppRoutes.offerRentSelectionView,
                  );
                },
                text: "Continue",
                isDisabled: preferredMoveInDate == null,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            10.verticalSpace,
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: StepIndicator(index: 1, totalSteps: 5),
            ),
          ],
        ),
      ),
    );
  }

  List<OnboardingPageData> _reserveOnboardingPages() {
    const assetPath = 'assets/tutorial/reserve';
    return [
      OnboardingPageData(
        title: 'Make Your Offer',
        description:
            'Choose the monthly rent you\'d like to offer for this home.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Add Your Income',
        description:
            'Share your income details so the owner can review your offer confidently.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Manage Occupants',
        description:
            'Add everyone who will be living in the home and manage their details.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Add Occupants You Like',
        description:
            'Include roommates or occupants you\'ve already matched with.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Offer Details In One Place',
        description:
            'Review your offer details, occupants, and key information before submitting.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Sign Your Offer',
        description:
            'Sign digitally to confirm and submit your offer securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Lease Details in One Place',
        description:
            'View lease terms, deposits, and next steps once your offer is accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'You\'re in Control',
        description:
            'Place an offer with confidence. You can cancel or change your offer before it\'s accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
