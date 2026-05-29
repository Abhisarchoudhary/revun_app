import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_state.dart';
import 'package:revun/app_pages/pets/cubit/pets_cubit.dart';
import 'package:revun/app_pages/pets/cubit/pets_state.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_icome_cubit.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_cubit.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_state.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../routes/app_pages.dart';

enum _RowRequirement { required, optional, requiredIfApplicable }

class AccountDetailFlowView extends StatefulWidget {
  const AccountDetailFlowView({super.key});

  @override
  State<AccountDetailFlowView> createState() => _AccountDetailFlowViewState();
}

class _AccountDetailFlowViewState extends State<AccountDetailFlowView> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    context.read<SourceOfIncomeCubit>()
      ..init()
      ..loadAllIncomeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      context.read<AccountDetailsCubit>().fetchAccountInformation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "My Details"),
      body: BlocBuilder<AccountDetailsCubit, AccountDetailsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(child: AppLoader());
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    12.verticalSpace,
                    _buildDescription(),
                    24.verticalSpace,
                    _buildRow(
                      iconPath: ImagePath.myDetails,
                      title: "Personal information",
                      value: state.personalInfoProgress,
                      requirement: _RowRequirement.required,
                      onTap: () {
                        context
                            .read<AccountDetailsCubit>()
                            .onPersonalInformationTap();
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.currentResidence,
                      title: "Current residence",
                      value: state.currentResidenceProgress,
                      requirement: _RowRequirement.required,
                      onTap: () {
                        context
                            .read<AccountDetailsCubit>()
                            .onCurrentResidenceTap();
                      },
                    ),
                    BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
                      builder: (context, state) {
                        return _buildRow(
                          iconPath: ImagePath.sourceOfIncome,
                          title: "Source of income",
                          value:
                              (state.sourceOfIncomeList?.length ?? 0)
                                  .toDouble(),
                          requirement: _RowRequirement.required,
                          onTap: () {
                            NavigationService.navigateTo(
                              AppRoutes.sourceOfIncomeView,
                              arguments: {'hideContinueButton': true},
                            );
                          },
                        );
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.references,
                      title: "References",
                      value: state.referencesProgress,
                      requirement: _RowRequirement.required,
                      onTap: () {
                        context.read<AccountDetailsCubit>().onReferencesTap();
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.emergencyContact,
                      title: "Emergency contact",
                      value: state.emergencyContactProgress,
                      requirement: _RowRequirement.optional,
                      onTap: () {
                        context
                            .read<AccountDetailsCubit>()
                            .onEmergencyContactTap();
                      },
                    ),
                    BlocBuilder<VehiclesCubit, VehiclesState>(
                      builder: (context, vehicleState) {
                        return _buildRow(
                          iconPath: ImagePath.vehicles,
                          title: "Vehicles",
                          value:
                              vehicleState.haveVehicle == HaveVehicle.no
                                  ? 100
                                  : state.vehiclesProgress,
                          requirement: _RowRequirement.requiredIfApplicable,
                          onTap: () {
                            if (state.vehiclesProgress > 0) {
                              NavigationService.navigateTo(
                                AppRoutes.vehiclesViewList,
                              );
                            } else {
                              context
                                  .read<AccountDetailsCubit>()
                                  .onVehiclesTap();
                            }
                          },
                        );
                      },
                    ),
                    BlocBuilder<PetsCubit, PetsState>(
                      builder: (context, petState) {
                        return _buildRow(
                          iconPath: ImagePath.pets,
                          title: "Pets",
                          value:
                              petState.havePets == HavePets.no
                                  ? 100
                                  : state.petsProgress,
                          requirement: _RowRequirement.requiredIfApplicable,
                          onTap: () {
                            if (state.petsProgress > 0.0) {
                              NavigationService.navigateTo(
                                AppRoutes.petsViewList,
                              );
                            } else {
                              context.read<AccountDetailsCubit>().onPetsTap();
                            }
                          },
                        );
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.bankDetails,
                      title: "Bank details",
                      value: state.bankDetailsProgress,
                      requirement: _RowRequirement.optional,
                      onTap: () {
                        context.read<AccountDetailsCubit>().onBankDetailsTap();
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.introductoryVideo,
                      title: "Introductory video",
                      value: state.introVideoProgress,
                      requirement: _RowRequirement.optional,
                      onTap: () {
                        context
                            .read<AccountDetailsCubit>()
                            .onIntroductoryVideoTap();
                      },
                    ),
                  ],
                ),
              ),
              BlocBuilder<SourceOfIncomeCubit, SourceOfIncomeState>(
                builder: (context, sourceState) {
                  return _buildBottomButton(state, sourceState);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDescription() {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text:
                "Complete all required sections below before submitting your agreement to lease.\n\n",
          ),
          TextSpan(
            text:
                "This should take about 2 minutes & helps ensure your application can be reviewed without delay.",
          ),
        ],
      ),
      style: AppTextStyleSU.regular16(
        AppColors.secondaryText,
        textHeight: 19.6 / 16,
      ),
    );
  }

  Widget _buildRow({
    required String iconPath,
    required String title,
    required double value,
    required _RowRequirement requirement,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.5.h),
        width: double.infinity,
        child: Row(
          children: [
            SvgIcon(assetPath: iconPath, height: 32.h, width: 32.w),
            21.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
            ),
            _buildStatusIndicator(value, requirement),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(double value, _RowRequirement requirement) {
    if (value != 0) {
      // Filled — show edit icon + "Edit"
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit_outlined, size: 14.sp, color: AppColors.subTextColor),
          4.horizontalSpace,
          Text("Edit", style: AppTextStyleSU.regular14(AppColors.subTextColor)),
        ],
      );
    }

    // Not filled — show requirement label + arrow
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRequirementLabel(requirement),
        4.horizontalSpace,
        Icon(
          Icons.chevron_right_rounded,
          color: AppColors.primaryColor,
          size: 24.sp,
        ),
      ],
    );
  }

  Widget _buildRequirementLabel(_RowRequirement requirement) {
    switch (requirement) {
      case _RowRequirement.required:
        return Text(
          "Required",
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontStyle: FontStyle.italic,
            fontSize: 12.sp,
            height: 1,
            color: AppColors.errorTextColor,
          ),
        );
      case _RowRequirement.optional:
        return Text(
          "Optional",
          style: TextStyle(
            fontFamily: 'Helvetica',
            fontStyle: FontStyle.italic,
            fontSize: 12.sp,
            height: 1,
            color: AppColors.subTextColor,
          ),
        );
      case _RowRequirement.requiredIfApplicable:
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: "Required ",
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontStyle: FontStyle.italic,
                  fontSize: 12.sp,
                  height: 1,
                  color: AppColors.errorTextColor,
                ),
              ),
              TextSpan(
                text: "(if Applicable)",
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontStyle: FontStyle.italic,
                  fontSize: 12.sp,
                  height: 1,
                  color: AppColors.subTextColor,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildBottomButton(
    AccountDetailsState state,
    SourceOfIncomeState sourceState,
  ) {
    final allRequiredFilled =
        state.personalInfoProgress > 0 &&
        state.currentResidenceProgress > 0 &&
        (sourceState.sourceOfIncomeList?.length ?? 0) > 0 &&
        state.referencesProgress > 0;
    return Container(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 12.h,
        bottom: 42.h,
      ),
      color: Colors.white,
      child: AppCommonButton(
        height: 50.h,
        width: double.infinity,
        text: "Continue",
        isDisabled: !allRequiredFilled,
        backgroundColor: AppColors.newPrimaryColor,
        borderColor: AppColors.newPrimaryColor,
        onPressed: () {
          NavigationService.goBack;
        },
      ),
    );
  }
}
