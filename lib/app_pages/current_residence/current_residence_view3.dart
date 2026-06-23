import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';

part 'widgets/living_with_family_friends_widget.dart';
part 'widgets/owned_mortgage_free_widget.dart';
part 'widgets/owned_with_mortgage_widget.dart';
part 'widgets/renting_widget.dart';
part 'widgets/shelter_widget.dart';

class CurrentResidenceView3 extends StatefulWidget {
  const CurrentResidenceView3({super.key});

  @override
  State<CurrentResidenceView3> createState() => _CurrentResidenceView3State();
}

class _CurrentResidenceView3State extends State<CurrentResidenceView3> {
  bool _hasSuccessfullyAutoFilled = false;
  bool _isKeyboardVisible = false;
  FocusNode? _rentFocusNode;

  void _onRentFocusNodeReady(FocusNode node) {
    _rentFocusNode?.removeListener(_onFocusChanged);
    _rentFocusNode = node;
    node.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _rentFocusNode?.hasFocus ?? false;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _rentFocusNode?.removeListener(_onFocusChanged);
    super.dispose();
  }

  @override
  void initState() {
    context.read<CurrentResidenceCubit>().init3();

    // Multiple auto-fill attempts with delays
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptAutoFill();
    });

    // Delayed auto-fill attempts
    Future.delayed(Duration(milliseconds: 500), () {
      if (!_hasSuccessfullyAutoFilled) {
        _attemptAutoFill();
      }
    });

    Future.delayed(Duration(milliseconds: 1000), () {
      if (!_hasSuccessfullyAutoFilled) {
        _attemptAutoFill();
      }
    });

    super.initState();
  }

  void _attemptAutoFill() {
    final accountDetailsCubit = context.read<AccountDetailsCubit>();
    final currentResidence = accountDetailsCubit.getCurrentResidence();
    if (currentResidence != null) {
      print('=== Attempting auto-fill for View 3 ===');
      print(
        'Current Residence housingStatus: ${currentResidence.housingStatus}',
      );
      print('Current Residence rentAmount: ${currentResidence.rentAmount}');
      print('Current Residence bedroom: ${currentResidence.bedroom}');
      print('Current Residence bathroom: ${currentResidence.bathroom}');

      context.read<CurrentResidenceCubit>().autoFillCurrentResidence(
        currentResidence,
      );
      _hasSuccessfullyAutoFilled = true;
      print('Auto-fill completed for Current Residence View 3');
    } else {
      print('No current residence data available for auto-fill in View 3');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CurrentResidenceCubit, CurrentResidenceState>(
      listener: (context, state) {
        // Try auto-fill if housing status is still empty after state changes
        if (!_hasSuccessfullyAutoFilled &&
            (state.selectedHousingStatus == null ||
                state.selectedHousingStatus!.isEmpty)) {
          _attemptAutoFill();
        }
      },
      builder: (context, state) {
        // No auto-fill in builder to prevent excessive calls

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).currentResidenceTitle,
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    flex: 1,
                    child: ListView(
                      // resizeToAvoidBottomInset is false so the list isn't
                      // shrunk by the keyboard. Add the keyboard inset (minus a
                      // little) to the bottom so a focused field can scroll
                      // clear of the keyboard and the toolbar.
                      padding: EdgeInsets.only(
                        left: 14.w,
                        right: 14.w,
                        top: 10.h,
                        bottom:
                            10.h +
                            (MediaQuery.of(context).viewInsets.bottom - 40.h)
                                .clamp(0.0, double.infinity),
                      ),
                      children: [
                        10.verticalSpace,
                        // Text(
                        //   "Current housing status",
                        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                        // ),
                        // 12.verticalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).currentResidenceCurrentHousingStatus,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),

                        8.verticalSpace,
                        BlocBuilder<
                          CurrentResidenceCubit,
                          CurrentResidenceState
                        >(
                          builder: (context, state) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.backButtonBorderColor,

                                width: 1.5,
                              ),
                            );
                            var focusedBorder = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.lightText,
                                width: 1.5,
                              ),
                            );
                            var errorBorder = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide(
                                color: AppColors.errorColor,
                                width: 1.5,
                              ),
                            );
                            return DropdownButtonFormField2<String>(
                              value: state.selectedHousingStatus,
                              isExpanded: true,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                border: border,
                                enabledBorder: border,
                                focusedBorder: focusedBorder,
                                errorBorder: errorBorder,
                                focusedErrorBorder: errorBorder,
                              ),
                              style: const TextStyle(
                                // 👈 Selected value style
                                fontFamily: "Helvetica",
                                fontWeight: FontWeight.w400,
                                fontSize: 18, // ✅ increase size here
                                height: 20 / 18, // line-height
                              ),
                              hint: Text(
                                AppLocalizations.of(
                                  context,
                                ).currentResidenceSelect,
                                style: AppTextStyleSU.regular18(
                                  AppColors.subTextColor2,
                                ),
                              ),
                              selectedItemBuilder: (context) {
                                final list =
                                    context
                                        .read<CurrentResidenceCubit>()
                                        .state
                                        .housingStatusList!;

                                return list.map((item) {
                                  return Text(
                                    item,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyleSU.regular18(
                                      AppColors
                                          .primaryColor, // Selected text color
                                    ),
                                  );
                                }).toList();
                              },
                              items:
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .state
                                      .housingStatusList!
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
                                  ).currentResidenceSelectHousingStatusError;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                context
                                    .read<CurrentResidenceCubit>()
                                    .selectHousingStatus(value);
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
                        24.verticalSpace,
                        BlocBuilder<
                          CurrentResidenceCubit,
                          CurrentResidenceState
                        >(
                          builder: (context, state) {
                            print(state.selectedHousingStatus);
                            switch (state.selectedHousingStatus) {
                              case 'Rented':
                                return RentingWidget(
                                  key: const ValueKey('rented_widget'),
                                  onFocusNodeReady: _onRentFocusNodeReady,
                                );
                              case 'Owned – With Mortgage':
                                return OwnedWithMortgageWidget(
                                  key: const ValueKey('owned_mortgage_widget'),
                                  onFocusNodeReady: _onRentFocusNodeReady,
                                );
                              case 'Owned – Mortgage-free':
                                return OwnedMortgageFreeWidget(
                                  key: const ValueKey('owned_free_widget'),
                                );
                              case 'Living with Family/ friends':
                                return LivingWithFamilyFriendsWidget(
                                  key: const ValueKey('family_widget'),
                                  onFocusNodeReady: _onRentFocusNodeReady,
                                );
                              case 'Shelter':
                                return ShelterWidget(
                                  key: const ValueKey('shelter_widget'),
                                );
                              default:
                                return const SizedBox.shrink(
                                  key: ValueKey('empty_widget'),
                                );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      children: [
                        BlocBuilder<
                          CurrentResidenceCubit,
                          CurrentResidenceState
                        >(
                          builder: (context, state) {
                            return AppCommonButtonContainer(
                              height: 50.h,
                              onPressed: () {
                                if (state.isLoading)
                                  return; // Prevent clicks during loading

                                final cubit =
                                    context.read<CurrentResidenceCubit>();
                                if (!context
                                    .read<CurrentResidenceCubit>()
                                    .isForm3Valid) {
                                  return;
                                }
                                final cubitState = cubit.state;
                                print(
                                  "-----${cubitState.selectedHousingStatus}",
                                );
                                if (cubitState.selectedHousingStatus !=
                                    'Rented') {
                                  cubit.onNextButton2Pressed(context);
                                } else if (context
                                    .read<CurrentResidenceCubit>()
                                    .isForm3Valid) {
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onNextButton3Pressed(context);
                                } else {
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .validateForm3();
                                }
                              },
                              backgroundColor:
                                  context
                                          .read<CurrentResidenceCubit>()
                                          .isForm3Valid
                                      ? AppColors.newPrimaryColor
                                      : AppColors.lightWhiteTextColor,
                              text:
                                  '', // Empty text since we're using child property
                              borderRadius: BorderRadius.circular(16.r),
                              child:
                                  state.isLoading
                                      ? LoadingIndicator()
                                      : Text(
                                        state.selectedHousingStatus != 'Rented'
                                            ? AppLocalizations.of(
                                              context,
                                            ).currentResidenceSave
                                            : AppLocalizations.of(
                                              context,
                                            ).currentResidenceNext,
                                        style: AppTextStyleSU.semiBold18(
                                          context
                                                  .read<CurrentResidenceCubit>()
                                                  .isForm3Valid
                                              ? AppColors.textWhiteColor
                                              : AppColors.buttonDisabledColor,
                                        ),
                                      ),
                            );
                          },
                        ),
                        16.verticalSpace,
                        // HalfStepIndicator(index: 3, totalSteps: 10),
                        24.verticalSpace,
                      ],
                    ),
                  ),
                ],
              ),
              if (_isKeyboardVisible && _rentFocusNode != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: KeyboardToolbar(
                    inBottomNavigationBar: true,
                    focusNodes: [_rentFocusNode!],
                    doneLabel:
                        context
                                    .watch<CurrentResidenceCubit>()
                                    .state
                                    .selectedHousingStatus !=
                                'Rented'
                            ? AppLocalizations.of(context).currentResidenceSave
                            : AppLocalizations.of(context).currentResidenceNext,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
