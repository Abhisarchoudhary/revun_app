import 'dart:ui';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/invite_tenant/cubit/add_tetants_state.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_sourceIcome_cubit.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../../../common_widget/app_common_button.dart';
import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/loading_indicator.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../../../utils/navigation.dart';
import '../../cubit/add_tentants_cubit.dart';

class AddTenantInformation extends StatefulWidget {
  final bool isSourceOfIncome;
  final bool showStepIndicator;
  const AddTenantInformation({
    super.key,
    this.showStepIndicator = true,
    this.isSourceOfIncome = true,
  });

  @override
  State<AddTenantInformation> createState() => _AddTenantInformationState();
}

class _AddTenantInformationState extends State<AddTenantInformation> {
  final governmentIDFormatter = MaskTextInputFormatter(
    mask: '##### #### ####',
    filter: {"#": RegExp(r'[0-9a-zA-Z]')},
  );

  final socialInsuranceNumberFormatter = MaskTextInputFormatter(
    mask: '### ### ###',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
  }

  bool creditcard = false;
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TenantInformationCubit, TenantInformationState>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).inviteTenantPersonalInformation,
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      20.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).inviteTenantGender,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.primaryText,
                                  ),
                                ),
                                12.verticalSpace,
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).inviteTenantSelectYourGender,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.lightText,
                                  ),
                                ),
                                4.verticalSpace,
                                Container(
                                  height: 50,
                                  child: Builder(
                                    builder: (context) {
                                      var border = OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        borderSide: BorderSide(
                                          color:
                                              state.genderError != null &&
                                                      state
                                                              .genderError!
                                                              .isError ==
                                                          true
                                                  ? AppColors.errorColor
                                                  : state.selectedGender != null
                                                  ? AppColors.lightText
                                                  : AppColors
                                                      .backButtonBorderColor,
                                          width: 1.5,
                                        ),
                                      );
                                      return DropdownButtonFormField2<String>(
                                        isExpanded: true,
                                        style: AppTextStyleSU.regular16(
                                          AppColors.primaryText,
                                        ),
                                        decoration: InputDecoration(
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                vertical: 16,
                                              ),
                                          border: border,
                                          enabledBorder: border,
                                          focusedBorder: border,
                                          errorBorder: border,
                                          focusedErrorBorder: border,
                                        ),
                                        hint: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).inviteTenantSelect,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.lightText,
                                          ),
                                        ),
                                        value: state.selectedGender,
                                        items:
                                            (context
                                                        .read<
                                                          TenantInformationCubit
                                                        >()
                                                        .state
                                                        .genderList ??
                                                    [])
                                                .map(
                                                  (
                                                    item,
                                                  ) => DropdownMenuItem<String>(
                                                    value: item,
                                                    child: Text(
                                                      item,
                                                      style:
                                                          AppTextStyleSU.regular16(
                                                            AppColors
                                                                .primaryText,
                                                          ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                        validator: (value) {
                                          if (value == null) {
                                            return AppLocalizations.of(
                                              context,
                                            ).inviteTenantPleaseSelectGender;
                                          }
                                          return null;
                                        },
                                        onChanged: (value) {
                                          context
                                              .read<TenantInformationCubit>()
                                              .selectGender(value);
                                        },
                                        buttonStyleData: const ButtonStyleData(
                                          padding: EdgeInsets.only(right: 8),
                                        ),
                                        iconStyleData: const IconStyleData(
                                          icon: Icon(
                                            Icons.keyboard_arrow_down,
                                            color: AppColors.primaryColor,
                                          ),
                                          iconSize: 24,
                                        ),
                                        dropdownStyleData: DropdownStyleData(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                        ),
                                        menuItemStyleData:
                                            const MenuItemStyleData(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                            ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).inviteTenantMaritalStatus,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).inviteTenantSelectMaritalStatus,
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      4.verticalSpace,
                      Container(
                        height: 50,
                        child: Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color:
                                    state.maritalStatusError != null &&
                                            state.maritalStatusError!.isError ==
                                                true
                                        ? AppColors.errorColor
                                        : state.selectedMaritalStatus != null
                                        ? AppColors.lightText
                                        : AppColors.backButtonBorderColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<String>(
                              isExpanded: true,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                border: border,
                                enabledBorder: border,
                                focusedBorder: border,
                                errorBorder: border,
                                focusedErrorBorder: border,
                              ),
                              hint: Text(
                                AppLocalizations.of(context).inviteTenantSelect,
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                              value: state.selectedMaritalStatus,
                              items:
                                  (context
                                              .read<TenantInformationCubit>()
                                              .state
                                              .maritalStatusList ??
                                          [])
                                      .map(
                                        (item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(
                                            item,
                                            style: AppTextStyleSU.regular16(
                                              AppColors.primaryText,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                              validator: (value) {
                                if (value == null) {
                                  return AppLocalizations.of(
                                    context,
                                  ).inviteTenantPleaseSelectGender;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                context
                                    .read<TenantInformationCubit>()
                                    .selectMaritalStatus(value);
                              },
                              buttonStyleData: const ButtonStyleData(
                                padding: EdgeInsets.only(right: 8),
                              ),
                              iconStyleData: const IconStyleData(
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.primaryColor,
                                ),
                                iconSize: 24,
                              ),
                              dropdownStyleData: DropdownStyleData(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              menuItemStyleData: const MenuItemStyleData(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                            );
                          },
                        ),
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(context).inviteTenantCreditScore,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).inviteTenantSelectCreditScore,
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      4.verticalSpace,
                      Container(
                        height: 50,
                        child: Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color:
                                    state.creditScoreError != null &&
                                            state.creditScoreError!.isError ==
                                                true &&
                                            !creditcard
                                        ? AppColors.errorColor
                                        : state.selectedCreditScore != null
                                        ? AppColors.lightText
                                        : AppColors.backButtonBorderColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<String>(
                              isExpanded: true,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                border: border,
                                enabledBorder: border,
                                focusedBorder: border,
                                errorBorder: border,
                                focusedErrorBorder: border,
                              ),
                              hint: Text(
                                AppLocalizations.of(context).inviteTenantSelect,
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                              value: state.selectedCreditScore,
                              items:
                                  (context
                                              .read<TenantInformationCubit>()
                                              .state
                                              .creditScoreList ??
                                          [])
                                      .map(
                                        (item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(
                                            item,
                                            style: AppTextStyleSU.regular16(
                                              AppColors.primaryText,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                              validator: (value) {
                                if (value == null && !creditcard) {
                                  return AppLocalizations.of(
                                    context,
                                  ).inviteTenantPleaseSelectCreditScore;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                context
                                    .read<TenantInformationCubit>()
                                    .selectCreditScore(value);
                              },
                              buttonStyleData: const ButtonStyleData(
                                padding: EdgeInsets.only(right: 8),
                              ),
                              iconStyleData: const IconStyleData(
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.primaryColor,
                                ),
                                iconSize: 24,
                              ),
                              dropdownStyleData: DropdownStyleData(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              menuItemStyleData: const MenuItemStyleData(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                            );
                          },
                        ),
                      ),
                      16.verticalSpace,
                      InkWell(
                        borderRadius: BorderRadius.circular(24.r),
                        onTap: () {
                          // Check if credit score is selected
                          if (state.selectedCreditScore != null) {
                            // If credit score is selected, show generating dialog
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _showGeneratingDialog();
                            });
                          } else {
                            // If no credit score selected, show generating dialog and enable button
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _showGeneratingDialog();
                            });
                          }
                        },
                        child: Container(
                          height: 72.h,
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.disableButtonColor,
                              width: 1.5.w,
                            ),
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantCreditReport,
                                    style: AppTextStyleSU.regular18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                              creditcard
                                  ? Row(
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).inviteTenantPending,
                                        style: AppTextStyleSU.regular12(
                                          AppColors.lightText,
                                        ).copyWith(fontStyle: FontStyle.italic),
                                      ),
                                      12.horizontalSpace,
                                      Container(
                                        height: 35,
                                        width: 35,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.all(0),
                                          icon: Icon(
                                            Icons.remove_red_eye_rounded,
                                            color: Colors.black,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            if (creditcard) {
                                              _showReportPendingDialog();
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  )
                                  : Row(
                                    children: [
                                      // Text(
                                      //   "Required",
                                      //   style: AppTextStyleSU.regular12(
                                      //     AppColors.errorColor,
                                      //   ).copyWith(fontStyle: FontStyle.italic),
                                      // ),
                                      // 12.horizontalSpace,
                                      Container(
                                        padding: EdgeInsets.only(
                                          top: 5.h,
                                          bottom: 5.h,
                                          left: 10.w,
                                          right: 6.w,
                                        ),
                                        // padding: EdgeInsets.symmetric(
                                        //   vertical: 5.h,
                                        //   horizontal: 6.w,
                                        // ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor,
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              ).inviteTenantOrderReport,
                                              style: AppTextStyleSU.semiBold14(
                                                AppColors.textWhiteColor,
                                              ),
                                            ),
                                            8.horizontalSpace,
                                            Container(
                                              width: 34.w,
                                              height: 30.h,
                                              decoration: BoxDecoration(
                                                color: AppColors.textWhiteColor,
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                // shape: BoxShape.circle, // circular shape
                                              ),
                                              alignment:
                                                  Alignment
                                                      .center, // center text inside
                                              child: Padding(
                                                padding: EdgeInsets.all(4.w),
                                                child: Text(
                                                  "\$19",
                                                  style:
                                                      AppTextStyleSU.semiBold14(
                                                        AppColors.blackColor,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            // Show Skip button only if credit score is selected

                                            // Container(
                                            //   padding: EdgeInsets.all(4.w),
                                            //   decoration: BoxDecoration(
                                            //     color: AppColors.textWhiteColor,
                                            //     borderRadius: BorderRadius.circular(16.r),
                                            //   ),
                                            //   child: Text(
                                            //     "\$19",
                                            //     style: AppTextStyleSU.semiBold14(
                                            //       AppColors.blackColor,
                                            //     ),
                                            //   ),
                                            // ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                            ],
                          ),
                        ),
                      ),

                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).inviteTenantUnlockFullReport,
                        style: AppTextStyleSU.regular14(
                          AppColors.lightText,
                          textHeight: 20 / 14,
                        ),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<TenantInformationCubit, TenantInformationState>(
                  builder: (context, state) {
                    return AppCommonButtonContainer(
                      height: 50.h,
                      onPressed: () {
                        print("creditcard: $creditcard");
                        {
                          if ((context
                                      .read<TenantInformationCubit>()
                                      .isSecondFormValid &&
                                  (state.selectedCreditScore != null ||
                                      creditcard)) &&
                              !state.isLoading) {
                            // Go directly to next page

                            context
                                .read<AddTetantSourceOfIncomeCubit>()
                                .clearSelectedSource();
                            NavigationService.navigateTo(
                              AppRoutes.AddtetantssourceOfIncomeView,
                            );
                          } else if (!state.isLoading) {
                            context
                                .read<TenantInformationCubit>()
                                .checkSecondFormValidation();
                          }
                        }
                      },
                      backgroundColor:
                          (context
                                      .read<TenantInformationCubit>()
                                      .isSecondFormValid &&
                                  (state.selectedCreditScore != null ||
                                      creditcard))
                              ? AppColors.primaryColor
                              : Colors.grey[300],
                      text: '',
                      borderRadius: BorderRadius.circular(16.r),
                      child:
                          state.isLoading
                              ? LoadingIndicator()
                              : Text(
                                AppLocalizations.of(context).inviteTenantSaveAndNext,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.textWhiteColor,
                                ),
                              ),
                    );
                  },
                ),
                24.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGeneratingDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2), // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24.w, height: 24.h),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              AppLocalizations.of(context).inviteTenantGenerating,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                              textAlign:
                                  TextAlign.center, // centers text in Expanded
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF001D3D4D).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantYourPrefix,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantCreditReportSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantReportGeneratingBody,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantMyDetailsSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantPageSuffix,
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/creadit_report.png",
                            height: 239.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonButton(
                          height: 50,
                          width: double.infinity,
                          text: AppLocalizations.of(context).continueButton,
                          onPressed: () {
                            setState(() {
                              creditcard = true;
                            });
                            Navigator.of(context).pop();
                            // Just pop the dialog, don't navigate to another page
                          },
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReportPendingDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2), // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24.w, height: 24.h),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).inviteTenantCreditReportPending,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                              textAlign:
                                  TextAlign.center, // centers text in Expanded
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF001D3D4D).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantYourPrefix,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantCreditReportSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantReportPendingBody,
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantMyDetailsSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text:
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantReportPendingSuffix,
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/creadit_report.png",
                            height: 239.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonButton(
                          height: 50,
                          width: double.infinity,
                          text: AppLocalizations.of(context).continueButton,
                          onPressed: () async {
                            Navigator.of(context).pop();
                            // Clear all source of income state values

                            // _showCompleteDialog();
                          },
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
