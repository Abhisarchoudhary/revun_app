import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class PropertyAssessmentOwnerBePresentPage extends StatefulWidget {
  const PropertyAssessmentOwnerBePresentPage({super.key});

  @override
  State<PropertyAssessmentOwnerBePresentPage> createState() =>
      _PropertyAssessmentOwnerBePresentPageState();
}

class _PropertyAssessmentOwnerBePresentPageState
    extends State<PropertyAssessmentOwnerBePresentPage> {
  final TextEditingController lockerCodeController = TextEditingController();
  final FocusNode _lockerCodeFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _lockerCodeFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  initState() {
    super.initState();
    _lockerCodeFocusNode.addListener(_updateKeyboardVisibility);
    context.read<AddPropertyCubit>().initPropertyAssessmentOwnerBePresent();
  }

  @override
  void dispose() {
    lockerCodeController.dispose();
    _lockerCodeFocusNode.removeListener(_updateKeyboardVisibility);
    _lockerCodeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyPropertyAssessment,
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyScheduleEvent,
              style: AppTextStyleSU.semiBold16(
                AppColors.lightText,
                textHeight: 18 / 16,
              ),
            ),
            8.verticalSpace,
            Text(
              AppLocalizations.of(context).addPropertyOwnerPresentQuestion,
              style: AppTextStyleSU.semiBold24(
                AppColors.primaryText,
                textHeight: 32 / 24,
              ),
            ),
            16.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                var border = OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color:
                        state.propertyAssessmentData?.ownerAvailableOrNot ==
                                null
                            ? AppColors.backButtonBorderColor
                            : AppColors.lightText,
                    width: 1.5,
                  ),
                );
                return SizedBox(
                  height: 50.h,
                  child: DropdownButtonFormField2<OwnerAvailableOrNot>(
                    isExpanded: true,
                    iconStyleData: IconStyleData(
                      icon: Container(
                        margin: EdgeInsets.only(right: 16.w),
                        width: 12.w,
                        child: SvgIcon(assetPath: ImagePath.downArrowIcon),
                      ),
                    ),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: border,
                      enabledBorder: border,
                      focusedBorder: border,
                      errorBorder: border,
                      focusedErrorBorder: border,
                    ),
                    hint: Text(
                      context
                              .read<AddPropertyCubit>()
                              .state
                              .propertyAssessmentData
                              ?.ownerAvailableOrNot
                              ?.name
                              .tocapitalizeFirstLetter() ??
                          AppLocalizations.of(context).addPropertySelect,
                      style: AppTextStyleSU.regular14(AppColors.lightText),
                    ),
                    items:
                        OwnerAvailableOrNot.values
                            .map(
                              (item) => DropdownMenuItem<OwnerAvailableOrNot>(
                                value: item,
                                child: Text(
                                  item.name.tocapitalizeFirstLetter(),
                                  style: AppTextStyleSU.regular14(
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
                        ).addPropertySelectLockerStorage;
                      }
                      return null;
                    },
                    onChanged: (value) {
                      context
                          .read<AddPropertyCubit>()
                          .selectOwnerAvailableOrNot(value);
                    },
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    menuItemStyleData: const MenuItemStyleData(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                );
              },
            ),
            24.verticalSpace,
            BlocBuilder<AddPropertyCubit, AddPropertyState>(
              builder: (context, state) {
                if (state.propertyAssessmentData?.ownerAvailableOrNot == null ||
                    state.propertyAssessmentData?.ownerAvailableOrNot ==
                        OwnerAvailableOrNot.yes) {
                  return const SizedBox.shrink();
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).addPropertyPropertyKeysLocation,
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                height: 40.h,
                                width: 40.w,
                                decoration: BoxDecoration(
                                  color: AppColors.backButtonBGColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: SvgIcon(
                                    assetPath: ImagePath.key,
                                    height: 25.h,
                                  ),
                                ),
                              ),
                              12.horizontalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).addPropertyKeysLocation,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryColor,
                                  textHeight: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: BlocBuilder<
                            AddPropertyCubit,
                            AddPropertyState
                          >(
                            builder: (context, state) {
                              var border = OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color:
                                      state
                                                  .propertyAssessmentData
                                                  ?.keyLocation ==
                                              null
                                          ? AppColors.backButtonBorderColor
                                          : AppColors.lightText,
                                  width: 1.5,
                                ),
                              );
                              return SizedBox(
                                height: 40.h,
                                child: DropdownButtonFormField2<KeyLocation>(
                                  isExpanded: true,
                                  iconStyleData: IconStyleData(
                                    icon: Container(
                                      margin: EdgeInsets.only(right: 16.w),
                                      width: 12.w,
                                      child: SvgIcon(
                                        assetPath: ImagePath.downArrowIcon,
                                      ),
                                    ),
                                  ),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    errorBorder: border,
                                    focusedErrorBorder: border,
                                  ),
                                  hint: Text(
                                    context
                                            .read<AddPropertyCubit>()
                                            .state
                                            .propertyAssessmentData
                                            ?.keyLocation
                                            ?.displayName ??
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertySelect,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  items:
                                      KeyLocation.values
                                          .map(
                                            (
                                              item,
                                            ) => DropdownMenuItem<KeyLocation>(
                                              value: item,
                                              child: Text(
                                                item.displayName,
                                                style: AppTextStyleSU.regular14(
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
                                      ).addPropertySelectKeyLocation;
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    context
                                        .read<AddPropertyCubit>()
                                        .selectKeyLocation(value);
                                  },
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
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    if (state.propertyAssessmentData?.keyLocation != null &&
                        state.propertyAssessmentData?.keyLocation !=
                            KeyLocation.frontDesk) ...[
                      16.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  height: 40.h,
                                  width: 40.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.backButtonBGColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: SvgIcon(
                                      assetPath: ImagePath.locker,
                                      height: 25.h,
                                    ),
                                  ),
                                ),
                                12.horizontalSpace,
                                Text(
                                  state.propertyAssessmentData?.keyLocation ==
                                          KeyLocation.doorCode
                                      ? AppLocalizations.of(
                                        context,
                                      ).addPropertyDoorCode
                                      : AppLocalizations.of(
                                        context,
                                      ).addPropertyLockboxCode,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.primaryColor,
                                    textHeight: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocBuilder<
                              AddPropertyCubit,
                              AddPropertyState
                            >(
                              builder: (context, state) {
                                return SizedBox(
                                  height: 40.h,
                                  child: AppTextField(
                                    hintText:
                                        AppLocalizations.of(
                                          context,
                                        ).addPropertyEnter,
                                    keyboardType: TextInputType.number,
                                    focusNode: _lockerCodeFocusNode,
                                    textInputAction: TextInputAction.done,
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .updateKeyCode(value);
                                    },
                                    borderColor:
                                        lockerCodeController.text.isEmpty
                                            ? AppColors.backButtonBorderColor
                                            : AppColors.lightText,
                                    focusedColor:
                                        lockerCodeController.text.isEmpty
                                            ? AppColors.backButtonBorderColor
                                            : AppColors.lightText,
                                    controller: lockerCodeController,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
                Spacer(),
                BlocBuilder<AddPropertyCubit, AddPropertyState>(
                  builder: (context, state) {
                    return AppCommonButtonContainer(
                      text: AppLocalizations.of(context).save,
                      onPressed: () {
                        context
                            .read<AddPropertyCubit>()
                            .propertyAssessmentOwnerBePresentSaveButtonClicked();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      isDisabled:
                          (state.propertyAssessmentData?.ownerAvailableOrNot ==
                                  null ||
                              (state.propertyAssessmentData?.ownerAvailableOrNot ==
                                      OwnerAvailableOrNot.no &&
                                  (state.propertyAssessmentData?.keyLocation ==
                                          null ||
                                      (state.propertyAssessmentData?.keyLocation !=
                                              KeyLocation.frontDesk &&
                                          (state
                                                      .propertyAssessmentData
                                                      ?.keyLocation !=
                                                  null &&
                                              (state
                                                          .propertyAssessmentData
                                                          ?.keyCode ==
                                                      null ||
                                                  lockerCodeController
                                                      .text
                                                      .isEmpty)))))),
                    );
                  },
                ),
                24.verticalSpace,
              ],
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_lockerCodeFocusNode]),
            ),
        ],
      ),
    );
  }
}

extension on String {
  String tocapitalizeFirstLetter() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
