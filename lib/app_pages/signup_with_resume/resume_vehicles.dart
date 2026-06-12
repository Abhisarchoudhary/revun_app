import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/common_dropdown.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class ResumeVehicles extends StatefulWidget {
  const ResumeVehicles({super.key});

  @override
  State<ResumeVehicles> createState() => _ResumeVehiclesState();
}

class _ResumeVehiclesState extends State<ResumeVehicles> {
  final ValueNotifier<String?> _hasVehicle = ValueNotifier(null);
  final ValueNotifier<String?> _vehicleType = ValueNotifier(null);
  final ValueNotifier<String?> _manufacturer = ValueNotifier(null);
  final ValueNotifier<String?> _carOwnership = ValueNotifier(null);
  final ValueNotifier<String> _mileage = ValueNotifier('');
  final ValueNotifier<String> _vehicleModel = ValueNotifier('');
  final ValueNotifier<String> _licensePlate = ValueNotifier('');
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();

  final FocusNode _mileageFocusNode = FocusNode();
  final FocusNode _vehicleModelFocusNode = FocusNode();
  final FocusNode _licensePlateFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _mileageFocusNode.hasFocus ||
        _vehicleModelFocusNode.hasFocus ||
        _licensePlateFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _mileageFocusNode.addListener(_updateKeyboardVisibility);
    _vehicleModelFocusNode.addListener(_updateKeyboardVisibility);
    _licensePlateFocusNode.addListener(_updateKeyboardVisibility);
  }

  static const List<String> _yesNoOptions = ['Yes', 'No'];

  static const List<String> _vehicleTypes = [
    'Car',
    'SUV',
    'Truck',
    'Van',
    'Motorcycle',
    'Other',
  ];

  static const List<String> _manufacturers = [
    'Honda',
    'Toyota',
    'Ford',
    'BMW',
    'Mercedes',
    'Hyundai',
    'Other',
  ];

  static const List<String> _ownershipOptions = [
    'Own',
    'Lease',
    'Finance',
    'Rental',
  ];

  @override
  void dispose() {
    _hasVehicle.dispose();
    _vehicleType.dispose();
    _manufacturer.dispose();
    _carOwnership.dispose();
    _mileage.dispose();
    _vehicleModel.dispose();
    _licensePlate.dispose();
    _isLoading.dispose();
    _mileageController.dispose();
    _vehicleModelController.dispose();
    _licensePlateController.dispose();
    _mileageFocusNode.removeListener(_updateKeyboardVisibility);
    _vehicleModelFocusNode.removeListener(_updateKeyboardVisibility);
    _licensePlateFocusNode.removeListener(_updateKeyboardVisibility);
    _mileageFocusNode.dispose();
    _vehicleModelFocusNode.dispose();
    _licensePlateFocusNode.dispose();
    super.dispose();
  }

  void _onSkip() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.resumeJobBoard,
      (route) => false,
    );
  }

  Future<void> _onSaveAndFinish() async {
    if (_isLoading.value) return;

    if (_hasVehicle.value == 'Yes') {
      _isLoading.value = true;
      final mileage = _mileage.value.trim();
      final mileageValue = mileage.isNotEmpty
          ? (int.tryParse(mileage) ??
              int.tryParse(mileage.replaceAll(RegExp(r'[^\d]'), '')))
          : null;
      final response = await AccountDetailsService.postAccountInfo({
        'type': 'VEHICLE_INFORMATION',
        'data': [
          {
            'type': _vehicleType.value ?? '',
            'make': _manufacturer.value ?? '',
            'model': _vehicleModel.value,
            'license_plate': _licensePlate.value,
            'car_ownership': _carOwnership.value ?? '',
            if (mileageValue != null) 'mileage': mileageValue,
          },
        ],
      }, isShowMessage: false);
      if (!mounted) return;
      _isLoading.value = false;

      if (response == null || response['success'] != true) {
        ShowAppMessage.showToast(
          (response?['message'] as String?) ??
              AppLocalizations.of(context).vehiclesFailedToSave,
          type: ToastType.error,
        );
        return;
      }
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.resumeJobBoard,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).vehiclesTitle,
        onSkip: _onSkip,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  _buildDropdownField(
                    label: AppLocalizations.of(context).vehiclesDoYouHaveAVehicle,
                    hint: AppLocalizations.of(context).vehiclesSelectHint,
                    notifier: _hasVehicle,
                    options: _yesNoOptions,
                    onChanged: (val) {
                      _hasVehicle.value = val;
                      if (val == 'No') {
                        _vehicleType.value = null;
                        _manufacturer.value = null;
                        _carOwnership.value = null;
                        _mileage.value = '';
                        _vehicleModel.value = '';
                        _licensePlate.value = '';
                        _mileageController.clear();
                        _vehicleModelController.clear();
                        _licensePlateController.clear();
                      }
                    },
                  ),
                  24.verticalSpace,
                  ValueListenableBuilder<String?>(
                    valueListenable: _hasVehicle,
                    builder: (_, value, __) {
                      if (value != 'Yes') return const SizedBox.shrink();
                      return _buildVehicleFields();
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [
                _mileageFocusNode,
                _vehicleModelFocusNode,
                _licensePlateFocusNode,
              ],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: AppLocalizations.of(context).vehiclesDone,
            )
          else
            _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildVehicleFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdownField(
          label: AppLocalizations.of(context).vehiclesVehicleType,
          hint: AppLocalizations.of(context).vehiclesSelectHint,
          notifier: _vehicleType,
          options: _vehicleTypes,
        ),
        24.verticalSpace,
        _buildDropdownField(
          label: AppLocalizations.of(context).vehiclesManufacturerName,
          hint: AppLocalizations.of(context).vehiclesSelectHint,
          notifier: _manufacturer,
          options: _manufacturers,
        ),
        24.verticalSpace,
        _buildMileageField(),
        24.verticalSpace,
        _buildModelAndPlateRow(),
        24.verticalSpace,
        _buildDropdownField(
          label: AppLocalizations.of(context).vehiclesCarOwnership,
          hint: AppLocalizations.of(context).vehiclesSelectHint,
          notifier: _carOwnership,
          options: _ownershipOptions,
        ),
        32.verticalSpace,
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
      child: Text(
        text,
        style: AppTextStyleSU.regular16(
          AppColors.secondaryText,
        ).copyWith(letterSpacing: 0.32),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required ValueNotifier<String?> notifier,
    required List<String> options,
    ValueChanged<String>? onChanged,
  }) {
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (_, value, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel(label),
            CommonDropdown(
              options: options,
              selectedValue: value,
              hintText: hint,
              onChanged: onChanged ?? (val) => notifier.value = val,
              height: 50.h,
              spacer: true,
              mainAxisAlignment: MainAxisAlignment.start,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ValueNotifier<String> notifier,
    TextInputType? keyboardType,
    Widget? suffixWidget,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.fieldBorderColor,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  onSubmitted: onSubmitted,
                  onChanged: (val) => notifier.value = val,
                  style: AppTextStyleSU.regular18(AppColors.primaryText),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (suffixWidget != null) ...[
                suffixWidget,
                16.horizontalSpace,
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMileageField() {
    return _buildTextField(
      label: AppLocalizations.of(context).vehiclesMileageOnVehicle,
      hint: '',
      controller: _mileageController,
      notifier: _mileage,
      keyboardType: TextInputType.number,
      focusNode: _mileageFocusNode,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) {
        FocusScope.of(context).requestFocus(_vehicleModelFocusNode);
      },
      suffixWidget: Text(
        AppLocalizations.of(context).vehiclesKilometres,
        style: AppTextStyleSU.regular16(
          AppColors.lightText,
        ).copyWith(letterSpacing: 0.32),
      ),
    );
  }

  Widget _buildModelAndPlateRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildTextField(
            label: AppLocalizations.of(context).vehiclesVehicleModel,
            hint: '',
            controller: _vehicleModelController,
            notifier: _vehicleModel,
            focusNode: _vehicleModelFocusNode,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) {
              FocusScope.of(context).requestFocus(_licensePlateFocusNode);
            },
          ),
        ),
        16.horizontalSpace,
        Expanded(
          child: _buildTextField(
            label: AppLocalizations.of(context).vehiclesLicensePlate,
            hint: '',
            controller: _licensePlateController,
            notifier: _licensePlate,
            focusNode: _licensePlateFocusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return ValueListenableBuilder<String?>(
      valueListenable: _hasVehicle,
      builder: (_, hasVehicle, __) {
        if (hasVehicle == 'Yes') {
          return _buildSaveFinishBar();
        }
        return _buildSkipNextBar(hasVehicle);
      },
    );
  }

  Widget _buildSkipNextBar(String? hasVehicle) {
    final isEnabled = hasVehicle != null;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _onSkip,
              child: Container(
                height: 50.h,
                alignment: Alignment.center,
                child: Text(
                  AppLocalizations.of(context).vehiclesSkip,
                  style: AppTextStyleSU.semiBold18(
                    AppColors.newPrimaryColor,
                  ),
                ),
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLoading,
              builder: (_, isLoading, __) {
                final tappable = isEnabled && !isLoading;
                return GestureDetector(
                  onTap: tappable ? _onSaveAndFinish : null,
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: tappable
                          ? AppColors.newPrimaryColor
                          : AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context).vehiclesNext,
                            style: AppTextStyleSU.semiBold18(
                              tappable
                                  ? Colors.white
                                  : AppColors.disableButtonTextColor,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveFinishBar() {
    return ValueListenableBuilder<String?>(
      valueListenable: _vehicleType,
      builder: (_, vehicleType, __) {
        return ValueListenableBuilder<String?>(
          valueListenable: _manufacturer,
          builder: (_, manufacturer, __) {
            return ValueListenableBuilder<String?>(
              valueListenable: _carOwnership,
              builder: (_, ownership, __) {
                final isEnabled =
                    vehicleType != null &&
                    manufacturer != null &&
                    ownership != null;
                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                  color: Colors.white,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _isLoading,
                    builder: (_, isLoading, __) {
                      final tappable = isEnabled && !isLoading;
                      return GestureDetector(
                        onTap: tappable ? _onSaveAndFinish : null,
                        child: Container(
                          width: double.infinity,
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: tappable
                                ? AppColors.newPrimaryColor
                                : AppColors.disableButtonColor,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          alignment: Alignment.center,
                          child: isLoading
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  AppLocalizations.of(context).vehiclesSaveAndFinish,
                                  style: AppTextStyleSU.semiBold18(
                                    tappable
                                        ? Colors.white
                                        : AppColors.disableButtonTextColor,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
