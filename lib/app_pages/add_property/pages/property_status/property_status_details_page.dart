import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class PropertyStatusDetailsPage extends StatefulWidget {
  const PropertyStatusDetailsPage({super.key});

  @override
  State<PropertyStatusDetailsPage> createState() =>
      _PropertyStatusDetailsPageState();
}

class _PropertyStatusDetailsPageState extends State<PropertyStatusDetailsPage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode firstNameFocusNode = FocusNode();
  final FocusNode lastNameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        firstNameFocusNode.hasFocus ||
        lastNameFocusNode.hasFocus ||
        phoneFocusNode.hasFocus ||
        emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    firstNameFocusNode.addListener(_updateKeyboardVisibility);
    lastNameFocusNode.addListener(_updateKeyboardVisibility);
    phoneFocusNode.addListener(_updateKeyboardVisibility);
    emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  @override
  void dispose() {
    firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    lastNameFocusNode.removeListener(_updateKeyboardVisibility);
    phoneFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    emailFocusNode.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).propertyStatusTitle,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Form(
            child: Stack(
              children: [
                Column(
                  children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    children: [
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(context).propertyStatusWhoOccupies,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).propertyStatusSelectOccupantType,
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      4.verticalSpace,
                      Builder(
                        builder: (context) {
                          var border = OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                              color:
                                  state
                                              .propertyStatusData
                                              ?.selectedOccupantType !=
                                          null
                                      ? AppColors.lightText
                                      : AppColors.backButtonBorderColor,
                              width: 1.5,
                            ),
                          );
                          return DropdownButtonFormField2<OccupantType>(
                            isExpanded: true,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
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
                              AppLocalizations.of(context).propertyStatusSelect,
                              style: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                            ),
                            value:
                                state.propertyStatusData?.selectedOccupantType,
                            items:
                                OccupantType.values
                                    .map(
                                      (item) => DropdownMenuItem<OccupantType>(
                                        value: item,
                                        child: Text(
                                          item.name.toCapitalizeFirstLetter(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              context
                                  .read<AddPropertyCubit>()
                                  .selectOccupantType(value);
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
                              offset: Offset(0, -8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            menuItemStyleData: const MenuItemStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                            ),
                          );
                        },
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).propertyStatusHowMuchNotice,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).propertyStatusSelectNoticePeriod,
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      4.verticalSpace,
                      Builder(
                        builder: (context) {
                          var border = OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                              color:
                                  state
                                              .propertyStatusData
                                              ?.selectedNoticePeriod !=
                                          null
                                      ? AppColors.lightText
                                      : AppColors.backButtonBorderColor,
                              width: 1.5,
                            ),
                          );
                          return DropdownButtonFormField2<NoticePeriod>(
                            isExpanded: true,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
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
                              AppLocalizations.of(context).propertyStatusSelect,
                              style: AppTextStyleSU.regular16(
                                AppColors.lightText,
                              ),
                            ),
                            value:
                                state.propertyStatusData?.selectedNoticePeriod,
                            items:
                                NoticePeriod.values
                                    .map(
                                      (item) => DropdownMenuItem<NoticePeriod>(
                                        value: item,
                                        child: Text(
                                          item.displayName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              context
                                  .read<AddPropertyCubit>()
                                  .selectNoticePeriod(value);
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
                              offset: Offset(0, -8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            menuItemStyleData: const MenuItemStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                            ),
                          );
                        },
                      ),
                      24.verticalSpace,
                      if (state.propertyStatusData?.selectedOccupantType !=
                              null &&
                          state.propertyStatusData?.selectedOccupantType ==
                              OccupantType.tenant) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).propertyStatusTenantName,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  12.verticalSpace,
                                  MyAccountTextField(
                                    controller: firstNameController,
                                    focusNode: firstNameFocusNode,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (p0) {
                                      lastNameFocusNode.requestFocus();
                                    },
                                    labelText: AppLocalizations.of(
                                      context,
                                    ).propertyStatusEnterFirstName,
                                    labelTextSize: 14.sp,
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .tenantFirstNameChanged(value);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            16.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "",
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                  12.verticalSpace,
                                  MyAccountTextField(
                                    focusNode: lastNameFocusNode,
                                    controller: lastNameController,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        phoneFocusNode.requestFocus(),
                                    labelText: AppLocalizations.of(
                                      context,
                                    ).propertyStatusEnterLastName,
                                    labelTextSize: 14.sp,
                                    onChanged: (value) {
                                      context
                                          .read<AddPropertyCubit>()
                                          .tenantLastNameChanged(value);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        24.verticalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).propertyStatusMobileNumber,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryText,
                          ),
                        ),
                        12.verticalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).propertyStatusEnterPhoneNumber,
                          style: AppTextStyleSU.regular14(AppColors.lightText),
                        ),
                        4.verticalSpace,
                        Builder(
                          builder: (context) {
                            var border = OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color:
                                    state
                                                .propertyStatusData
                                                ?.tenantPhoneNumber !=
                                            null
                                        ? AppColors
                                            .lightText // ✅ Filled state color
                                        : AppColors
                                            .backButtonBorderColor, // ✅ Empty state color
                                width: 1.5,
                              ),
                            );

                            return IntlPhoneField(
                              controller: phoneController,
                              focusNode: phoneFocusNode,
                              inputFormatters: [phoneMaskFormatter],
                              disableLengthCheck: true,
                              showDropdownIcon: false,
                              flagsButtonPadding: EdgeInsets.only(left: 8.w),
                              dropdownTextStyle: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                              dropdownDecoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              initialCountryCode: 'CA',
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) =>
                                  emailFocusNode.requestFocus(),
                              onChanged: (phone) {
                                context
                                    .read<AddPropertyCubit>()
                                    .tenantPhoneNumberChanged(phone);
                              },
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(
                                  context,
                                ).propertyStatusPhoneNumberHint,
                                hintStyle: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 16,
                                ),
                                errorBorder: border,
                                border: border,
                                enabledBorder: border,
                                focusedBorder: border,
                              ),
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryText,
                              ),
                            );
                          },
                        ),
                        24.verticalSpace,
                        Text(
                          AppLocalizations.of(
                            context,
                          ).propertyStatusEmailAddress,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryText,
                          ),
                        ),
                        12.verticalSpace,
                        MyAccountTextField(
                          controller: emailController,
                          focusNode: emailFocusNode,
                          textInputAction: TextInputAction.done,
                          labelText: AppLocalizations.of(
                            context,
                          ).propertyStatusEnterEmailAddress,
                          labelTextSize: 14.sp,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) {
                            context.read<AddPropertyCubit>().tenantEmailChanged(
                              value,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 16.w,
                        right: 16.w,
                        bottom: 24.h,
                      ),
                      child: Column(
                        children: [
                          AppCommonButtonContainer(
                            text: AppLocalizations.of(context).save,
                            isDisabled:
                                state.propertyStatusData?.selectedOccupantType ==
                                    null ||
                                state.propertyStatusData?.selectedNoticePeriod ==
                                    null ||
                                (state.propertyStatusData?.selectedOccupantType ==
                                        OccupantType.tenant &&
                                    (state.propertyStatusData?.tenantFirstName ==
                                            null ||
                                        state
                                                .propertyStatusData
                                                ?.tenantFirstName
                                                ?.isEmpty ==
                                            true ||
                                        state.propertyStatusData?.tenantLastName ==
                                            null ||
                                        state
                                                .propertyStatusData
                                                ?.tenantLastName
                                                ?.isEmpty ==
                                            true ||
                                        state
                                                .propertyStatusData
                                                ?.tenantPhoneNumber ==
                                            null ||
                                        state.propertyStatusData?.tenantEmail ==
                                            null ||
                                        state
                                                .propertyStatusData
                                                ?.tenantEmail
                                                ?.isEmpty ==
                                            true ||
                                        !isValidEmail(
                                          state.propertyStatusData!.tenantEmail!,
                                        ))),
                            onPressed: () {
                              context
                                  .read<AddPropertyCubit>()
                                  .propertyStatusDetailsSaveClicked();
                            },
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          16.verticalSpace,
                          PercentageStepIndicator(
                            totalSteps: 6,
                            currentStep: 2,
                            percentageCompleted: 50,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_isKeyboardVisible)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                    child: KeyboardToolbar(
                      focusNodes: [
                        firstNameFocusNode,
                        lastNameFocusNode,
                        phoneFocusNode,
                        emailFocusNode,
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

extension on String {
  String toCapitalizeFirstLetter() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }
}
