import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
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
      appBar: CommonAppbar(title: AppLocalizations.of(context).accountDetailsMyDetailsTitle),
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
                      title: AppLocalizations.of(context).accountDetailsPersonalInformationRow,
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
                      title: AppLocalizations.of(context).accountDetailsCurrentResidenceRow,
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
                          title: AppLocalizations.of(context).accountDetailsSourceOfIncomeRow,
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
                      title: AppLocalizations.of(context).accountDetailsReferencesRow,
                      value: state.referencesProgress,
                      requirement: _RowRequirement.required,
                      onTap: () {
                        context.read<AccountDetailsCubit>().onReferencesTap();
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.emergencyContact,
                      title: AppLocalizations.of(context).accountDetailsEmergencyContactRow,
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
                          title: AppLocalizations.of(context).accountDetailsVehiclesRow,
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
                          title: AppLocalizations.of(context).accountDetailsPetsRow,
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
                      title: AppLocalizations.of(context).accountDetailsBankDetailsRow,
                      value: state.bankDetailsProgress,
                      requirement: _RowRequirement.optional,
                      onTap: () {
                        context.read<AccountDetailsCubit>().onBankDetailsTap();
                      },
                    ),
                    _buildRow(
                      iconPath: ImagePath.introductoryVideo,
                      title: AppLocalizations.of(context).accountDetailsIntroductoryVideoRow,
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
            text: AppLocalizations.of(context).accountDetailsCompleteRequiredSections,
          ),
          TextSpan(
            text: AppLocalizations.of(context).accountDetailsTakesTwoMinutes,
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
          Text(AppLocalizations.of(context).accountDetailsEditAction, style: AppTextStyleSU.regular14(AppColors.subTextColor)),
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
          AppLocalizations.of(context).accountDetailsRequiredLabel,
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
          AppLocalizations.of(context).accountDetailsOptionalLabel,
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
                text: AppLocalizations.of(context).accountDetailsRequiredPrefix,
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontStyle: FontStyle.italic,
                  fontSize: 12.sp,
                  height: 1,
                  color: AppColors.errorTextColor,
                ),
              ),
              TextSpan(
                text: AppLocalizations.of(context).accountDetailsIfApplicableSuffix,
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
        text: AppLocalizations.of(context).accountDetailsContinueButton,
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
