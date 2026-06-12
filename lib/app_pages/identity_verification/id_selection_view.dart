import 'dart:ui';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';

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
    context.read<IdentityCubit>().updateCountrySelection("Canada", "🇨🇦");
  }

  @override
  Widget build(BuildContext context) {
    return FeatureOnboardingOverlay(
      preferencesKey: PreferencesKeys.getVerifiedOnboardingSeen,
      pages: _getVerifiedOnboardingPages(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).identityVerificationTitle,
          fontSize: 16.sp,
        ),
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
                    AppLocalizations.of(context).identityVerificationIdIssuingCountry,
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
                            labelText: AppLocalizations.of(context).identityVerificationSearch,
                            hintText: AppLocalizations.of(context).identityVerificationStartTypingToSearch,
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: const Color(0xFF8C98A8).withOpacity(0.2),
                              ),
                            ),
                          ),
                        ),
                        onSelect: (Country country) {
                          context.read<IdentityCubit>().updateCountrySelection(
                            country.name,
                            country.flagEmoji,
                          );
                        },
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
                                  : AppLocalizations.of(context).identityVerificationSelectCountry,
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
                          _sampleIdCard(ImagePath.sampleIdCardFrontImage),
                          12.horizontalSpace,
                          _sampleIdCard(ImagePath.sampleIdCardBackImage),
                          12.horizontalSpace,
                          _sampleIdCard(ImagePath.canadaPassportImage),
                          12.horizontalSpace,
                          _sampleIdCard(ImagePath.canadaIdImage),
                        ],
                      ),
                    ),
                  if (state.selectedCountry.isNotEmpty) 32.verticalSpace,
                  if (state.selectedCountry.isNotEmpty)
                    Text(
                      state.selectedCountry == "Canada"
                          ? AppLocalizations.of(context).identityVerificationSelectIdType
                          : AppLocalizations.of(context).identityVerificationSelectDocumentType,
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
                  if (state.selectedCountry.isEmpty) Spacer(),
                  12.verticalSpace,
                  AppCommonButton(
                    text: AppLocalizations.of(context).identityVerificationContinue,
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
                          AppLocalizations.of(context).identityVerificationSelectIdToUpload,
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

  Widget _sampleIdCard(String image) => Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Image.asset(
          image,
          height: 204.h,
          width: 321.w,
          fit: BoxFit.fill,
        ),
      ),
      Positioned(
        bottom: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 321.w,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 10,
                children: [
                  Text(
                    AppLocalizations.of(context).identityVerificationSampleId,
                    style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  List<OnboardingPageData> _getVerifiedOnboardingPages() {
    const assetPath = 'assets/tutorial/get_verified';
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingVerify,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingYourIdentity,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).identityVerificationOnboardingVerifyDescription,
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
                text: AppLocalizations.of(context).identityVerificationOnboardingUpload,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingYourId,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).identityVerificationOnboardingUploadDescription,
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
                text: AppLocalizations.of(context).identityVerificationOnboardingTakeA,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingSelfie,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).identityVerificationOnboardingSelfieDescription,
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
                text: AppLocalizations.of(context).identityVerificationOnboardingVerification,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingCheck,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).identityVerificationOnboardingCheckDescription,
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
                text: AppLocalizations.of(context).identityVerificationOnboardingYoure,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: AppLocalizations.of(context).identityVerificationOnboardingVerified,
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        description:
            AppLocalizations.of(context).identityVerificationOnboardingVerifiedDescription,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
