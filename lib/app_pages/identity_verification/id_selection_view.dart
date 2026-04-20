import 'dart:ui';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:rypm_app/app_pages/identity_verification/cubit/identity_state.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';

class IdSelectionView extends StatefulWidget {
  const IdSelectionView({super.key});

  @override
  State<IdSelectionView> createState() => _IdSelectionViewState();
}

class _IdSelectionViewState extends State<IdSelectionView> {
  @override
  void initState() {
    context.read<IdentityCubit>().resetState();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.getVerifiedOnboardingSeen,
      pages: _getVerifiedOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(title: "Identity Verification", fontSize: 16.sp),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: BlocBuilder<IdentityCubit, IdentityState>(
            builder: (context, state) {
              final identityCubit = context.read<IdentityCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.verticalSpace,
                  Text(
                    "ID Issuing Country",
                    style: AppTextStyleSU.semiBold24(AppColors.textBlackColor),
                  ),
                  24.verticalSpace,
                  InkWell(
                    onTap: () {
                      showCountryPicker(
                        context: context,
                        countryListTheme: CountryListThemeData(
                          flagSize: 25,
                          backgroundColor: Colors.white,
                          textStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                          bottomSheetHeight:
                              MediaQuery.of(context).size.height / 1.45,
                          //Optional. Sets the border radius for the bottomsheet.
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20.0),
                            topRight: Radius.circular(20.0),
                          ),
                          //Optional. Styles the search field.
                          inputDecoration: InputDecoration(
                            labelText: 'Search',
                            hintText: 'Start typing to search',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: const Color(0xFF8C98A8).withOpacity(0.2),
                              ),
                            ),
                          ),
                        ),
                        onSelect:
                            (Country country) => context
                                .read<IdentityCubit>()
                                .updateCountrySelection(
                                  country.name,
                                  country.flagEmoji,
                                ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.disableButtonColor),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          Text(
                            state.selectedCountryFlag,
                            style: AppTextStyleSU.regular24(
                              AppColors.primaryText,
                            ),
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Text(
                              state.selectedCountry.isNotEmpty
                                  ? state.selectedCountry
                                  : "Select Country",
                              style: AppTextStyleSU.regular16(
                                state.selectedCountry.isNotEmpty
                                    ? AppColors.primaryText
                                    : AppColors.lightText,
                              ),
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_outlined, size: 24),
                        ],
                      ),
                    ),
                  ),
                  if (state.selectedCountry.isNotEmpty &&
                      state.selectedCountry == "Canada")
                    24.verticalSpace,
                  if (state.selectedCountry.isNotEmpty &&
                      state.selectedCountry == "Canada")
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: Image.asset(
                                  ImagePath.sampleIdCardFrontImage,
                                  height: 204.h,
                                  width: 321.w,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(16.r),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: Container(
                                      width: 321.w,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor
                                            .withOpacity(.5),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        spacing: 10,
                                        children: [
                                          Text(
                                            "Sample ID",
                                            style: AppTextStyleSU.regular16(
                                              AppColors.textWhiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          12.horizontalSpace,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(
                              ImagePath.sampleIdCardBackImage,
                              height: 204.h,
                              width: 321.w,
                            ),
                          ),
                          12.horizontalSpace,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(
                              ImagePath.canadaPassportImage,
                              height: 204.h,
                              width: 321.w,
                            ),
                          ),
                          12.horizontalSpace,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(
                              ImagePath.canadaIdImage,
                              height: 204.h,
                              width: 321.w,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (state.selectedCountry.isNotEmpty) 32.verticalSpace,
                  if (state.selectedCountry.isNotEmpty)
                    Text(
                      state.selectedCountry == "Canada"
                          ? "Select ID Type"
                          : "Select document Type",
                      style: AppTextStyleSU.semiBold24(
                        AppColors.textBlackColor,
                      ),
                    ),
                  if (state.selectedCountry.isNotEmpty) 24.verticalSpace,
                  if (state.selectedCountry.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: verificationOptionList.length,
                        padding: EdgeInsets.zero,
                        separatorBuilder: (context, index) => 13.verticalSpace,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap:
                                () => context
                                    .read<IdentityCubit>()
                                    .updateCarSelectedIndex(index),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 13.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color:
                                    state.selectedIdCardIndex == index
                                        ? AppColors.newPrimaryColor.withValues(
                                          alpha: 0.04,
                                        )
                                        : null,
                                border: Border.all(
                                  color:
                                      state.selectedIdCardIndex == index
                                          ? AppColors.newPrimaryColor
                                          : AppColors.fieldBorderColor,
                                  width:
                                      state.selectedIdCardIndex == index
                                          ? 2
                                          : 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SvgPicture.asset(
                                    verificationOptionList[index]['image'],
                                    height: 24.h,
                                    width: 24.w,
                                    fit: BoxFit.fill,
                                  ),
                                  12.horizontalSpace,
                                  Text(
                                    verificationOptionList[index]['title'],
                                    style:
                                        state.selectedIdCardIndex == index
                                            ? AppTextStyleSU.semiBold16(
                                              AppColors.textBlackColor,
                                            )
                                            : AppTextStyleSU.regular16(
                                              AppColors.textBlackColor,
                                            ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  // 24.verticalSpace,
                  // RichText(
                  //   text: TextSpan(
                  //     children: [
                  //       TextSpan(
                  //         text: "Your info is handled according to our ",
                  //         style: AppTextStyleSU.regular14(
                  //           AppColors.textBlackColor,
                  //           textHeight: 1.5,
                  //         ),
                  //       ),
                  //       TextSpan(
                  //         text: "Privacy Policy.",
                  //         style: AppTextStyleSU.semiBold14(
                  //           AppColors.textBlackColor,
                  //           isUnderline: true,
                  //           textHeight: 1.5,
                  //         ),
                  //       ),
                  //       TextSpan(
                  //         text: " learn more about ",
                  //         style: AppTextStyleSU.regular14(
                  //           AppColors.textBlackColor,
                  //           textHeight: 1.5,
                  //         ),
                  //       ),
                  //       TextSpan(
                  //         text: "identity verification.",
                  //         style: AppTextStyleSU.semiBold14(
                  //           AppColors.textBlackColor,
                  //           isUnderline: true,
                  //           textHeight: 1.5,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  if (state.selectedCountry.isEmpty) Spacer(),
                  12.verticalSpace,
                  AppCommonButton(
                    text: "Continue",
                    height: 50.h,
                    backgroundColor: AppColors.newPrimaryColor,
                    borderColor: Colors.transparent,
                    isDisabled: state.selectedIdCardIndex == -1,
                    fontStyle: AppTextStyleSU.semiBold18(
                      AppColors.textWhiteColor,
                    ),
                    onPressed: () {
                      if (state.selectedIdCardIndex == -1) {
                        ShowAppMessage.showToast(
                          "Please select id to upload.",
                          type: ToastType.error,
                        );
                      } else {
                        identityCubit.idVerification();

                        // NavigationService.navigateTo(
                        //   AppRoutes.idUploadView,
                        //   arguments: {
                        //     'isMultiple':
                        //         verificationOptionList[state
                        //             .selectedIdCardIndex]['isBackside'],
                        //     'idName':
                        //         verificationOptionList[state
                        //             .selectedIdCardIndex]['title'],
                        //   },
                        // );
                      }
                    },
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  42.verticalSpace,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<OnboardingPageData> _getVerifiedOnboardingPages() {
    const assetPath = 'assets/tutorial/get_verified';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Verify',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Your Identity',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Verification helps keep our community safe and allows you to access all features in the app.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Upload',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Your ID',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Choose your ID type and take a clear photo. We\'ll guide you step by step.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Take a ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Selfie',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Take a quick selfie so we can confirm it matches your ID.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Verification',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: ' Check',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            'Your ID and selfie are securely checked for accuracy and authenticity.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'You\'re ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Verified',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            'Your identity is confirmed. You\'re now ready to use the app and move forward with confidence.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
