import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_cubit.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/keyboard_scroll.dart';
import 'package:revun/utils/svg_icon.dart';

class VehiclesView extends StatefulWidget {
  const VehiclesView({super.key});

  @override
  State<VehiclesView> createState() => _VehiclesViewState();
}

class _VehiclesViewState extends State<VehiclesView> {
  int _currentStep = 1;
  final TextEditingController vehicleModelController = TextEditingController();
  final TextEditingController vehicleLicensePlateController =
      TextEditingController();
  final TextEditingController makeSearchController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode vehicleModelFocusNode = FocusNode();
  final FocusNode vehicleLicensePlateFocusNode = FocusNode();

  // Controls the form ListView so a focused field can be scrolled above the
  // keyboard (the Scaffold uses resizeToAvoidBottomInset: false).
  final ScrollController _scrollController = ScrollController();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        vehicleModelFocusNode.hasFocus || vehicleLicensePlateFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  /// On focus, wait for the keyboard to animate in, then lift the field above it.
  void _autoScrollOnFocus(FocusNode node) {
    if (!node.hasFocus) return;
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted || !node.hasFocus) return;
      scrollFocusedAboveKeyboard(node, _scrollController);
    });
  }

  final MaskTextInputFormatter licensePlateFormatter = MaskTextInputFormatter(
    mask: '#### ###',
    filter: {"#": RegExp(r'[0-9a-zA-Z]')},
  );

  @override
  void initState() {
    super.initState();
    // Apply formatter to any existing text in the license plate controller
    _applyLicensePlateFormatting();
    vehicleModelFocusNode.addListener(_updateKeyboardVisibility);
    vehicleLicensePlateFocusNode.addListener(_updateKeyboardVisibility);

    // Auto-scroll a tapped field above the keyboard.
    for (final node in [vehicleModelFocusNode, vehicleLicensePlateFocusNode]) {
      node.addListener(() => _autoScrollOnFocus(node));
    }
  }

  void _goToNextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _goToNextPage() {
    // Navigate to the next page directly
    context.read<VehiclesCubit>().onNextStep(context);
  }

  void _goToPreviousStep() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _applyLicensePlateFormatting() {
    if (vehicleLicensePlateController.text.isNotEmpty) {
      final formattedValue = licensePlateFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: vehicleLicensePlateController.text),
      );
      vehicleLicensePlateController.value = formattedValue;
    }
  }

  void _syncControllersWithState(VehiclesState state) {
    // If state values are null/empty, clear the controllers
    if (state.model == null || state.model!.isEmpty) {
      if (vehicleModelController.text.isNotEmpty) {
        vehicleModelController.clear();
      }
    } else if (state.model != vehicleModelController.text) {
      vehicleModelController.text = state.model!;
    }

    // Sync license plate controller
    if (state.licensePlate == null || state.licensePlate!.isEmpty) {
      if (vehicleLicensePlateController.text.isNotEmpty) {
        vehicleLicensePlateController.clear();
      }
    } else if (state.licensePlate != vehicleLicensePlateController.text) {
      vehicleLicensePlateController.text = state.licensePlate!;
      _applyLicensePlateFormatting();
    }
  }

  void _clearTextControllers() {
    vehicleModelController.clear();
    vehicleLicensePlateController.clear();
    makeSearchController.clear();
  }

  // Helper method to handle form submission
  void _handleFormSubmit() {
    final state = context.read<VehiclesCubit>().state;
    if (state.haveVehicle == HaveVehicle.yes) {
      if (context.read<VehiclesCubit>().isFormValid) {
        context.read<VehiclesCubit>().onNextStep(context);
      } else {
        context.read<VehiclesCubit>().checkFormValidation();
      }
    } else {
      Navigator.of(context).pop();
      // NavigationService.navigateTo(AppRoutes.petsView);
    }
  }

  @override
  void dispose() {
    vehicleModelController.dispose();
    vehicleLicensePlateController.dispose();
    makeSearchController.dispose();

    // Dispose FocusNodes
    vehicleModelFocusNode.removeListener(_updateKeyboardVisibility);
    vehicleLicensePlateFocusNode.removeListener(_updateKeyboardVisibility);
    vehicleModelFocusNode.dispose();
    vehicleLicensePlateFocusNode.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).vehiclesTitle,
        leading: InkWell(
          onTap: () {
            if (_currentStep > 1) {
              _goToPreviousStep();
            } else {
              Navigator.of(context).pop();
            }
          },
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: 40.h,
            width: 40.w,
            child: Center(
              child: SvgIcon(
                assetPath: ImagePath.backThemeIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<VehiclesCubit, VehiclesState>(
        builder: (context, state) {
          _syncControllersWithState(state);

          // Step 2: Show the complete vehicle details form
          return Stack(
            children: [
              SafeArea(
                top: false,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        controller: _scrollController,
                        // resizeToAvoidBottomInset is false so the list isn't
                        // shrunk by the keyboard. Add the keyboard inset plus
                        // extra room so the auto-scroll can lift even the lowest
                        // field clear of the keyboard and the toolbar.
                        padding: EdgeInsets.only(
                          left: 14.w,
                          right: 14.w,
                          bottom: MediaQuery.of(context).viewInsets.bottom > 0
                              ? MediaQuery.of(context).viewInsets.bottom + 80.h
                              : 0.0,
                        ),
                        children: [
                          24.verticalSpace,
                          // Show the same dropdown with selected value on page 2
                          Text(
                            AppLocalizations.of(context).vehiclesHaveVehicle,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor2,
                            ),
                          ),
                          8.verticalSpace,
                          Builder(
                            builder: (context) {
                              var border = OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color:
                                      (state.haveVehicleError != null &&
                                              state.haveVehicleError!.isError)
                                          ? AppColors.errorColor
                                          : AppColors.backButtonBorderColor,
                                  width: 1.5,
                                ),
                              );
                              return DropdownButtonFormField2<HaveVehicle>(
                                isExpanded: true,
                                value: state.haveVehicle,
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
                                  AppLocalizations.of(context).vehiclesSelect,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.lightText,
                                  ),
                                ),
                                selectedItemBuilder: (context) {
                                  return HaveVehicle.values.map((item) {
                                    return Text(
                                      item.label,
                                      style: AppTextStyleSU.regular18(
                                        AppColors.primaryText,
                                      ),
                                    );
                                  }).toList();
                                },
                                items:
                                    HaveVehicle.values
                                        .map(
                                          (item) =>
                                              DropdownMenuItem<HaveVehicle>(
                                                value: item,
                                                child: Text(
                                                  item.label,
                                                  style:
                                                      AppTextStyleSU.regular16(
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
                                    ).vehiclesHaveVehicleValidation;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  context
                                      .read<VehiclesCubit>()
                                      .selectHaveVehicle(value);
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
                          // Show vehicle form only if user has a vehicle
                          if (state.haveVehicle == HaveVehicle.yes) ...[
                            // Text(
                            //   "Type",
                            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                            // ),
                            // 12.verticalSpace,
                            Text(
                              AppLocalizations.of(context).vehiclesVehicleType,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                            4.verticalSpace,

                            Builder(
                              builder: (context) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color:
                                        (state.typeError != null &&
                                                state.typeError!.isError)
                                            ? AppColors.errorColor
                                            : AppColors.backButtonBorderColor,
                                    width: 1.5,
                                  ),
                                );
                                return DropdownButtonFormField2<VehicleType>(
                                  isExpanded: true,
                                  value: state.type,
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
                                    AppLocalizations.of(context).vehiclesSelect,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  selectedItemBuilder: (context) {
                                    return VehicleType.values.map((item) {
                                      return Text(
                                        item.title,
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      );
                                    }).toList();
                                  },
                                  items:
                                      VehicleType.values
                                          .map(
                                            (
                                              item,
                                            ) => DropdownMenuItem<VehicleType>(
                                              value: item,
                                              child: Text(
                                                item.title,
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
                                      ).vehiclesTypeValidation;
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    context
                                        .read<VehiclesCubit>()
                                        .selectVehicleType(value);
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
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                            24.verticalSpace,
                            // Add the rest of the vehicle form fields here
                            // Text(
                            //   "Make",
                            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                            // ),
                            // 12.verticalSpace,
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).vehiclesManufacturerName,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.subTextColor2,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ).copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                            4.verticalSpace,
                            Builder(
                              builder: (context) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color:
                                        (state.makeError != null &&
                                                state.makeError!.isError)
                                            ? AppColors.errorColor
                                            : AppColors.backButtonBorderColor,
                                    width: 1.5,
                                  ),
                                );
                                return DropdownButtonFormField2<VehicleMake>(
                                  isExpanded: true,
                                  value: state.make,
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
                                    AppLocalizations.of(context).vehiclesSelect,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  selectedItemBuilder: (context) {
                                    return VehicleMake.values.map((item) {
                                      return Text(
                                        item.title,
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      );
                                    }).toList();
                                  },
                                  items:
                                      VehicleMake.values
                                          .map(
                                            (
                                              item,
                                            ) => DropdownMenuItem<VehicleMake>(
                                              value: item,
                                              child: Text(
                                                item.title,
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
                                      ).vehiclesMakeValidation;
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    context
                                        .read<VehiclesCubit>()
                                        .selectVehicleMake(value);
                                    // After selecting make, move focus to model field
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(vehicleModelFocusNode);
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
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                  ),
                                  dropdownSearchData: DropdownSearchData(
                                    searchController: makeSearchController,
                                    searchInnerWidgetHeight: 50,
                                    searchInnerWidget: Container(
                                      height: 50,
                                      padding: const EdgeInsets.only(
                                        top: 8,
                                        bottom: 4,
                                        right: 8,
                                        left: 8,
                                      ),
                                      child: TextFormField(
                                        expands: true,
                                        maxLines: null,
                                        controller: makeSearchController,
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 8,
                                              ),
                                          hintText:
                                              AppLocalizations.of(
                                                context,
                                              ).vehiclesSearchHint,
                                          hintStyle: AppTextStyleSU.regular16(
                                            AppColors.lightText,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  AppColors
                                                      .backButtonBorderColor,
                                              width: 1,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  AppColors
                                                      .backButtonBorderColor,
                                              width: 1,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            borderSide: BorderSide(
                                              color: AppColors.primaryColor,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    searchMatchFn: (item, searchValue) {
                                      return item.value
                                          .toString()
                                          .toLowerCase()
                                          .contains(searchValue.toLowerCase());
                                    },
                                  ),
                                );
                              },
                            ),
                            24.verticalSpace,
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Text(
                                      //   "Model",
                                      //   style: AppTextStyleSU.semiBold18(
                                      //     AppColors.primaryText,
                                      //   ),
                                      // ),
                                      // 16.verticalSpace,
                                      BlocListener<
                                        VehiclesCubit,
                                        VehiclesState
                                      >(
                                        listenWhen:
                                            (previous, current) =>
                                                previous.model != current.model,
                                        listener: (context, state) {
                                          if (state.model == null) {
                                            vehicleModelController.clear();
                                          }
                                        },
                                        child: MyAccountTextField(
                                          hasError:
                                              state.modelError?.isError == true,
                                          controller: vehicleModelController,
                                          focusNode: vehicleModelFocusNode,
                                          labelText:
                                              AppLocalizations.of(
                                                context,
                                              ).vehiclesVehicleModel,
                                          labelTextSize: 16.sp,
                                          textInputAction: TextInputAction.next,
                                          onSubmitted: (_) {
                                            // Move focus to license plate field
                                            FocusScope.of(context).requestFocus(
                                              vehicleLicensePlateFocusNode,
                                            );
                                          },
                                          onChanged: (value) {
                                            context
                                                .read<VehiclesCubit>()
                                                .onVehicleModelChanged(value);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                16.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Text(
                                      //   "License plate",
                                      //   style: AppTextStyleSU.semiBold18(
                                      //     AppColors.primaryText,
                                      //   ),
                                      // ),
                                      // 16.verticalSpace,
                                      BlocListener<
                                        VehiclesCubit,
                                        VehiclesState
                                      >(
                                        listenWhen:
                                            (previous, current) =>
                                                previous.licensePlate !=
                                                current.licensePlate,
                                        listener: (context, state) {
                                          if (state.licensePlate == null) {
                                            vehicleLicensePlateController
                                                .clear();
                                          } else {
                                            _applyLicensePlateFormatting();
                                          }
                                        },
                                        child: MyAccountTextField(
                                          hasError:
                                              state
                                                  .licensePlateError
                                                  ?.isError ==
                                              true,
                                          controller:
                                              vehicleLicensePlateController,
                                          focusNode:
                                              vehicleLicensePlateFocusNode,
                                          labelText:
                                              AppLocalizations.of(
                                                context,
                                              ).vehiclesLicensePlate,
                                          labelTextSize: 16.sp,
                                          inputFormatters: [
                                            licensePlateFormatter,
                                          ],
                                          textInputAction: TextInputAction.done,
                                          onSubmitted: (_) {
                                            // Unfocus keyboard when done is pressed
                                            // User can then select ownership dropdown
                                            FocusScope.of(context).unfocus();
                                          },
                                          onChanged: (value) {
                                            context
                                                .read<VehiclesCubit>()
                                                .onVehicleLicensePlateChanged(
                                                  value,
                                                );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            24.verticalSpace,
                            // Text(
                            //   "Car ownership",
                            //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                            // ),
                            // 12.verticalSpace,
                            Text(
                              AppLocalizations.of(context).vehiclesCarOwnership,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                            4.verticalSpace,
                            Builder(
                              builder: (context) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color:
                                        (state.ownershipError != null &&
                                                state.ownershipError!.isError)
                                            ? AppColors.errorColor
                                            // : state.ownership != null
                                            // ? AppColors.lightText
                                            : AppColors.backButtonBorderColor,
                                    width: 1.5,
                                  ),
                                );
                                return DropdownButtonFormField2<
                                  VehicleOwnership
                                >(
                                  isExpanded: true,
                                  value: state.ownership,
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
                                    AppLocalizations.of(context).vehiclesSelect,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  items:
                                      VehicleOwnership.values
                                          .map(
                                            (item) => DropdownMenuItem<
                                              VehicleOwnership
                                            >(
                                              value: item,
                                              child: Text(
                                                item.title,
                                                style: AppTextStyleSU.regular16(
                                                  AppColors.primaryText,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                  selectedItemBuilder: (context) {
                                    return VehicleOwnership.values.map((item) {
                                      return Text(
                                        item.title,
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      );
                                    }).toList();
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return AppLocalizations.of(
                                        context,
                                      ).vehiclesOwnershipValidation;
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    context
                                        .read<VehiclesCubit>()
                                        .selectVehicleOwnership(value);
                                    // After selecting ownership, could submit or add another vehicle
                                    FocusScope.of(context).unfocus();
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
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                            24.verticalSpace,

                            // Add Additional Vehicle Button
                          ],
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    BlocBuilder<VehiclesCubit, VehiclesState>(
                      builder: (context, state) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              if (state.haveVehicle == HaveVehicle.yes) ...[
                                Center(
                                  child: InkWell(
                                    onTap: () {
                                      if (context
                                          .read<VehiclesCubit>()
                                          .isFormValid) {
                                        context
                                            .read<VehiclesCubit>()
                                            .addCurrentVehicleAndPrepareNext(
                                              context,
                                            );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).vehiclesFillAllFieldsMessage,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(25.r),
                                    child: Container(
                                      height: 40.h,
                                      width: 186.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        border: Border.all(
                                          color: AppColors.newPrimaryColor,
                                          width: 1.5.w,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SvgIcon(
                                            assetPath: ImagePath.additionalIcon,
                                            height: 14.h,
                                            width: 14.w,
                                            color: AppColors.newPrimaryColor,
                                          ),
                                          10.horizontalSpace,
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            ).vehiclesAdditionalVehicleInline,
                                            style: AppTextStyleSU.semiBold14(
                                              AppColors.newPrimaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                30.verticalSpace,
                              ],
                              AppCommonButtonContainer(
                                height: 50.h,
                                onPressed: () {
                                  _handleFormSubmit();
                                },
                                backgroundColor:
                                    context.read<VehiclesCubit>().isFormValid
                                        ? AppColors.newPrimaryColor
                                        : AppColors.lightWhiteTextColor,
                                text: "",
                                borderRadius: BorderRadius.circular(16.r),
                                child:
                                    state.isLoading
                                        ? const LoadingIndicator()
                                        : Text(
                                          AppLocalizations.of(
                                            context,
                                          ).vehiclesSave,
                                          style: AppTextStyleSU.semiBold16(
                                            context
                                                    .read<VehiclesCubit>()
                                                    .isFormValid
                                                ? AppColors.textWhiteColor
                                                : AppColors.buttonDisabledColor,
                                          ),
                                        ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    //  16.verticalSpace,
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    //   child: HalfStepIndicator(index: 5, totalSteps: 10),
                    // ),
                    10.verticalSpace,
                  ],
                ),
              ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(
                    focusNodes: [
                      vehicleModelFocusNode,
                      vehicleLicensePlateFocusNode,
                    ],
                    doneLabel: AppLocalizations.of(context).vehiclesSave,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
