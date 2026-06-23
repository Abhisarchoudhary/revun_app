import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/keyboard_scroll.dart';

import '../../common_widget/app_common_button_container.dart';
import '../../common_widget/loading_indicator.dart';
import '../../models/account_details/account_information_model.dart';
import '../../utils/constants.dart' as constants;
import 'cubit/emergency_contact_cubit.dart';
import 'cubit/emergency_contact_state.dart';

class EmergencyContactView extends StatefulWidget {
  const EmergencyContactView({super.key});

  @override
  State<EmergencyContactView> createState() => _EmergencyContactViewState();
}

class _EmergencyContactViewState extends State<EmergencyContactView> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController firstnameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // Add FocusNodes for text fields
  final FocusNode firstnameFocusNode = FocusNode();
  final FocusNode surnameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();

  // Controls the form ListView so a focused field can be scrolled above the
  // keyboard (the Scaffold uses resizeToAvoidBottomInset: false).
  final ScrollController _scrollController = ScrollController();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        firstnameFocusNode.hasFocus ||
        surnameFocusNode.hasFocus ||
        emailFocusNode.hasFocus ||
        phoneFocusNode.hasFocus;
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

  // Time known options for dropdown
  final List<String> timeKnownOptions = [
    'Less Than 1 Year',
    '1–2 Years',
    '2–3 Years',
    '3–4 Years',
    '4–5 Years',
    '5–6 Years',
    '6–7 Years',
    '7–8 Years',
    '8–9 Years',
    '9–10 Years',
    '10+ Years',
  ];

  // Relationship options for dropdown
  final List<String> relationshipOptions = [
    'Spouse',
    'Fiancé / Fiancée',
    'Partner (Live-in)',
    'Parent',
    'Child',
    'Sibling',
    'Relative (Cousin, Uncle, Aunt, etc.)',
    'Friend',
    'Roommate / Flatmate',
    'Colleague',
    'Employer',
    'Employee',
    'Guardian / Caretaker',
    'Other',
  ];

  // Add flag to track if submit was attempted
  bool hasAttemptedSubmit = false;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    context.read<EmergencyContactCubit>().init();
    _loadReferenceData();
    firstnameFocusNode.addListener(_updateKeyboardVisibility);
    surnameFocusNode.addListener(_updateKeyboardVisibility);
    emailFocusNode.addListener(_updateKeyboardVisibility);
    phoneFocusNode.addListener(_updateKeyboardVisibility);

    // Auto-scroll a tapped field above the keyboard.
    for (final node in [
      firstnameFocusNode,
      surnameFocusNode,
      emailFocusNode,
      phoneFocusNode,
    ]) {
      node.addListener(() => _autoScrollOnFocus(node));
    }

    super.initState();
  }

  Future<void> _loadReferenceData() async {
    try {
      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final emergencyData = accountDetailsCubit.getEmergencyContact();

      if (emergencyData != null) {
        // Push to cubit state
        context.read<EmergencyContactCubit>().autoFillContactData(
          emergencyData,
        );

        // Update UI controllers
        _updateControllersWithData(emergencyData);

        debugPrint('Auto-filled Reference Data: $emergencyData');
      } else {
        debugPrint('No reference data found');
      }
    } catch (e) {
      debugPrint('Error loading reference data: $e');
    }
  }

  void _updateControllersWithData(EmergencyContact referenceData) {
    if (referenceData.firstName?.isNotEmpty == true) {
      firstnameController.text = referenceData.firstName!;
      context.read<EmergencyContactCubit>().onFirstNameChanged(
        referenceData.firstName,
      );
    }

    if (referenceData.lastName?.isNotEmpty == true) {
      surnameController.text = referenceData.lastName!;
      context.read<EmergencyContactCubit>().onSurnameChanged(
        referenceData.lastName,
      );
    }

    if (referenceData.email?.isNotEmpty == true) {
      emailController.text = referenceData.email!;
      context.read<EmergencyContactCubit>().onEmailChanged(
        referenceData.email!,
      );
    }

    if (referenceData.mobileNumber?.isNotEmpty == true) {
      phoneController.text = referenceData.mobileNumber!;
      _applyPhoneFormatting();
      context.read<EmergencyContactCubit>().onPhoneChanged(
        countryCode: "+1", // or detect properly if stored
        number: referenceData.mobileNumber!,
        isButtonEnabled: referenceData.mobileNumber!.length >= 10,
      );
    }

    // Prefer the time-known returned by the API; fall back to the locally
    // saved value if the API didn't send one.
    final apiTimeKnown = referenceData.timeKnown;
    final savedTimeKnown =
        context.read<AccountDetailsCubit>().getEmergencyTimeKnown();
    final timeKnownToApply =
        (apiTimeKnown != null && apiTimeKnown.isNotEmpty)
            ? apiTimeKnown
            : savedTimeKnown;
    if (timeKnownToApply != null && timeKnownToApply.isNotEmpty) {
      context.read<EmergencyContactCubit>().onTimeKnownChanged(timeKnownToApply);
    }

    if (referenceData.relationship?.isNotEmpty == true) {
      // Find matching relationship option (case-insensitive)
      final relationshipValue = referenceData.relationship!.trim();

      // Try to find exact match (case-insensitive)
      String? matchedRelationship;
      try {
        matchedRelationship = relationshipOptions.firstWhere(
          (option) => option.toLowerCase() == relationshipValue.toLowerCase(),
        );
      } catch (e) {
        // If no exact match found, try to find partial match
        try {
          matchedRelationship = relationshipOptions.firstWhere(
            (option) =>
                relationshipValue.toLowerCase().contains(
                  option.toLowerCase(),
                ) ||
                option.toLowerCase().contains(relationshipValue.toLowerCase()),
          );
        } catch (e2) {
          // No match found, will leave unselected
          matchedRelationship = null;
        }
      }

      debugPrint('Loading relationship from API: $relationshipValue');
      debugPrint('Matched relationship: $matchedRelationship');

      // Only set if we found a match
      if (matchedRelationship != null) {
        context.read<EmergencyContactCubit>().onRelationshipChanged(
          matchedRelationship,
        );
      }
    }
  }

  void _applyPhoneFormatting() {
    if (phoneController.text.isNotEmpty) {
      final formattedValue = phoneMaskFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: phoneController.text),
      );
      phoneController.value = formattedValue;
    }
  }

  // Helper method to handle form submission
  void _handleFormSubmit() async {
    // Set flag that submit was attempted
    setState(() {
      hasAttemptedSubmit = true;
    });

    // Validate form before saving
    if (!context.read<EmergencyContactCubit>().isFormValid()) {
      return;
    }

    // Save the emergency contact data (including relationship)
    await context.read<EmergencyContactCubit>().saveEmergencyContactData(
      context,
    );

    // Navigate back after saving
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    // Dispose controllers
    phoneController.dispose();
    firstnameController.dispose();
    surnameController.dispose();
    emailController.dispose();

    // Dispose FocusNodes
    firstnameFocusNode.removeListener(_updateKeyboardVisibility);
    surnameFocusNode.removeListener(_updateKeyboardVisibility);
    emailFocusNode.removeListener(_updateKeyboardVisibility);
    phoneFocusNode.removeListener(_updateKeyboardVisibility);
    firstnameFocusNode.dispose();
    surnameFocusNode.dispose();
    emailFocusNode.dispose();
    phoneFocusNode.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).emergencyContactTitle,

        // actions: [
        //   TextButton(
        //     onPressed: () {
        //       Navigator.pop(context);
        //       NavigationService.navigateTo(AppRoutes.vehiclesView);
        //     },
        //     child: Text(
        //       "Skip",
        //       style: AppTextStyleSU.regular14(
        //         AppColors.primaryColor,
        //         isUnderline: true,
        //       ),
        //     ),
        //   ),
        // ],
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: BlocBuilder<EmergencyContactCubit, EmergencyContactState>(
                buildWhen: (previous, current) {
                  // Rebuild when validation states change or relationship changes
                  return previous.isEmailValid != current.isEmailValid ||
                      previous.isPhoneValid != current.isPhoneValid ||
                      previous.email != current.email ||
                      previous.phoneNumber != current.phoneNumber ||
                      previous.relationship != current.relationship ||
                      previous.timeKnown != current.timeKnown ||
                      previous.firstName != current.firstName ||
                      previous.surname != current.surname ||
                      hasAttemptedSubmit;
                },
                builder: (context, state) {
                  var phoneBorder = OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color:
                          (state.phoneNumber != null &&
                                      state.phoneNumber!.isNotEmpty &&
                                      state.isPhoneValid == false) ||
                                  (hasAttemptedSubmit &&
                                      (state.phoneNumber == null ||
                                          state.isPhoneValid == false))
                              ? AppColors
                                  .errorColor // Error state - red border
                              : AppColors
                                  .backButtonBorderColor, // Empty state color
                      width: 1.5,
                    ),
                  );
                  return Column(
                    children: [
                      Expanded(
                        child: ListView(
                          controller: _scrollController,
                          // resizeToAvoidBottomInset is false so the list isn't
                          // shrunk by the keyboard. Add the keyboard inset plus
                          // extra room so the auto-scroll can lift even the
                          // lowest field clear of the keyboard and the toolbar.
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom > 0
                                ? MediaQuery.of(context).viewInsets.bottom + 80.h
                                : 0.0,
                          ),
                          children: [
                            20.verticalSpace,
                            Text(
                              AppLocalizations.of(context).emergencyContactRelationship,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                            4.verticalSpace,
                            SizedBox(
                              height: 60.h,
                              child: Builder(
                                builder: (context) {
                                  var border = OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                      color:
                                          hasAttemptedSubmit &&
                                                  (state.relationship == null ||
                                                      state
                                                              .relationship
                                                              ?.isEmpty ==
                                                          true)
                                              ? AppColors.errorColor
                                              : AppColors.backButtonBorderColor,
                                      width: 1.5,
                                    ),
                                  );
                                  return DropdownButtonFormField2<String>(
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 13,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value:
                                        state.relationship != null &&
                                                relationshipOptions.contains(
                                                  state.relationship,
                                                )
                                            ? state.relationship
                                            : null,
                                    hint: Text(
                                      AppLocalizations.of(context).emergencyContactSelectHint,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                      ),
                                    ),
                                    selectedItemBuilder: (context) {
                                      return relationshipOptions.map((item) {
                                        return Text(
                                          item,
                                          style: AppTextStyleSU.regular18(
                                            AppColors.primaryText,
                                            textHeight: 24 / 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        relationshipOptions
                                            .map(
                                              (
                                                item,
                                              ) => DropdownMenuItem<String>(
                                                value: item,
                                                child: SizedBox(
                                                  height: 60,
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      item,
                                                      style:
                                                          AppTextStyleSU.regular16(
                                                            AppColors
                                                                .primaryText,
                                                            textHeight: 20 / 16,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(context).emergencyContactSelectRelationshipError;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      context
                                          .read<EmergencyContactCubit>()
                                          .onRelationshipChanged(value);
                                      // After selecting relationship, move focus to first name
                                      FocusScope.of(
                                        context,
                                      ).requestFocus(firstnameFocusNode);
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
                                      maxHeight: 300.h,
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
                            ),
                            20.verticalSpace,
                            MyAccountTextField(
                              hasError:
                                  hasAttemptedSubmit &&
                                  (state.firstName == null ||
                                      state.firstName?.isEmpty == true),
                              controller: firstnameController,
                              focusNode: firstnameFocusNode,
                              labelText: AppLocalizations.of(context).emergencyContactFirstName,
                              labelTextSize: 16.sp,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) {
                                // Move focus to surname field
                                FocusScope.of(
                                  context,
                                ).requestFocus(surnameFocusNode);
                              },
                              onChanged: (value) {
                                context
                                    .read<EmergencyContactCubit>()
                                    .onFirstNameChanged(value);
                              },
                            ),
                            16.verticalSpace,
                            MyAccountTextField(
                              hasError:
                                  hasAttemptedSubmit &&
                                  (state.surname == null ||
                                      state.surname?.isEmpty == true),
                              controller: surnameController,
                              focusNode: surnameFocusNode,
                              labelText: AppLocalizations.of(context).emergencyContactLastName,
                              labelTextSize: 16.sp,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) {
                                // Move focus to email field
                                FocusScope.of(
                                  context,
                                ).requestFocus(emailFocusNode);
                              },
                              onChanged: (value) {
                                context
                                    .read<EmergencyContactCubit>()
                                    .onSurnameChanged(value);
                              },
                            ),
                            24.verticalSpace,

                            MyAccountTextField(
                              hasError:
                                  (state.email != null &&
                                      state.email!.isNotEmpty &&
                                      state.isEmailValid == false) ||
                                  (hasAttemptedSubmit &&
                                      (state.email == null ||
                                          state.email?.isEmpty == true ||
                                          state.isEmailValid == false)),
                              controller: emailController,
                              focusNode: emailFocusNode,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) {
                                // Move focus to phone field
                                FocusScope.of(
                                  context,
                                ).requestFocus(phoneFocusNode);
                              },
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: AppLocalizations.of(context).emergencyContactEmail,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.subTextColor2,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                context
                                    .read<EmergencyContactCubit>()
                                    .onEmailChanged(value);
                              },
                            ),
                            24.verticalSpace,

                            RichText(
                              text: TextSpan(
                                style: AppTextStyleSU.regular12(
                                  AppColors.lightText,
                                ),
                                children: [
                                  TextSpan(
                                    text: AppLocalizations.of(context).emergencyContactPhoneNumber,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  // TextSpan(
                                  //   text: '(e.g.+1 (416) 123-4567)',
                                  //   style: AppTextStyleSU.regular14(
                                  //     AppColors.lightText,
                                  //   ).copyWith(fontStyle: FontStyle.italic),
                                  // ),
                                ],
                              ),
                            ),
                            4.verticalSpace,
                            IntlPhoneField(
                              controller: phoneController,
                              focusNode: phoneFocusNode,
                              inputFormatters: [phoneMaskFormatter],
                              disableLengthCheck: true,
                              showDropdownIcon: false,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                // Submit form when done is pressed on phone field
                                // Since Relationship dropdown comes after phone, we don't submit here
                                // Just unfocus to allow user to select relationship
                                FocusScope.of(context).unfocus();
                              },
                              flagsButtonPadding: EdgeInsets.only(left: 8.w),
                              dropdownTextStyle: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                              dropdownDecoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              initialCountryCode: 'CA',
                              onChanged: (phone) {
                                final rawNumber =
                                    phoneMaskFormatter
                                        .getUnmaskedText(); // removes mask
                                final isValid = constants.isValidPhoneNumber(
                                  rawNumber,
                                );
                                final isTenDigits = rawNumber.length == 10;
                                // Prevent duplicate countryCode display
                                if (rawNumber.isEmpty) {
                                  phoneController.clear();
                                }
                                print('isValid--$isValid');
                                context
                                    .read<EmergencyContactCubit>()
                                    .onPhoneChanged(
                                      countryCode: phone.countryCode,
                                      number: phone.number,
                                      isButtonEnabled: isTenDigits && isValid,
                                      showError:
                                          isTenDigits && !isValid
                                              ? AppLocalizations.of(context).emergencyContactInvalidMobileNumber
                                              : null,
                                    );
                              },
                              decoration: InputDecoration(
                                hintText: '(XXX) XXX-XXXX',
                                hintStyle: AppTextStyleSU.regular14(
                                  AppColors.lightText,
                                ),
                                // Your custom style
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 16,
                                ),
                                errorBorder: phoneBorder,
                                border: phoneBorder,
                                enabledBorder: phoneBorder,
                                focusedBorder: phoneBorder,
                              ),
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                            ),

                            24.verticalSpace,

                            Text(
                              AppLocalizations.of(context).emergencyContactTimeKnown,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                            4.verticalSpace,
                            SizedBox(
                              height: 60.h,
                              child: Builder(
                                builder: (context) {
                                  var border = OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                      color:
                                          hasAttemptedSubmit &&
                                                  (state.timeKnown == null ||
                                                      state
                                                              .timeKnown
                                                              ?.isEmpty ==
                                                          true)
                                              ? AppColors.errorColor
                                              : AppColors.backButtonBorderColor,
                                      width: 1.5,
                                    ),
                                  );
                                  return DropdownButtonFormField2<String>(
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 13,
                                          ),
                                      border: border,
                                      enabledBorder: border,
                                      focusedBorder: border,
                                      errorBorder: border,
                                      focusedErrorBorder: border,
                                    ),
                                    value:
                                        state.timeKnown != null &&
                                                timeKnownOptions.contains(
                                                  state.timeKnown,
                                                )
                                            ? state.timeKnown
                                            : null,
                                    hint: Text(
                                      AppLocalizations.of(context).emergencyContactSelectHint,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                      ),
                                    ),
                                    selectedItemBuilder: (context) {
                                      return timeKnownOptions.map((item) {
                                        return Text(
                                          item,
                                          style: AppTextStyleSU.regular18(
                                            AppColors.primaryText,
                                            textHeight: 24 / 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      }).toList();
                                    },
                                    items:
                                        timeKnownOptions
                                            .map(
                                              (
                                                item,
                                              ) => DropdownMenuItem<String>(
                                                value: item,
                                                child: SizedBox(
                                                  height: 60,
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      item,
                                                      style:
                                                          AppTextStyleSU.regular16(
                                                            AppColors
                                                                .primaryText,
                                                            textHeight: 20 / 16,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                    onChanged: (value) {
                                      context
                                          .read<EmergencyContactCubit>()
                                          .onTimeKnownChanged(value);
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
                                      maxHeight: 300.h,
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
                            ),
                            24.verticalSpace,
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      BlocBuilder<EmergencyContactCubit, EmergencyContactState>(
                        builder: (context, state) {
                          return AppCommonButtonContainer(
                            height: 50.h,
                            onPressed: () {
                              context
                                      .read<EmergencyContactCubit>()
                                      .isFormValid()
                                  ? _handleFormSubmit()
                                  : (setState(() {
                                    print("${hasAttemptedSubmit}");
                                    hasAttemptedSubmit = true;
                                  }));
                            },
                            backgroundColor:
                                context
                                        .read<EmergencyContactCubit>()
                                        .isFormValid()
                                    ? AppColors.newPrimaryColor
                                    : AppColors.lightWhiteTextColor,

                            text: "",
                            borderRadius: BorderRadius.circular(16.r),
                            child:
                                state.isLoading
                                    ? LoadingIndicator()
                                    : Text(
                                      AppLocalizations.of(context).emergencyContactSave,
                                      style: AppTextStyleSU.semiBold18(
                                        context
                                                .read<EmergencyContactCubit>()
                                                .isFormValid()
                                            ? AppColors.textWhiteColor
                                            : AppColors.buttonDisabledColor,
                                      ),
                                      // style: AppTextStyleSU.semiBold18(
                                      //   AppColors.textWhiteColor,
                                      // ),
                                    ),
                          );
                        },
                      ),

                      16.verticalSpace,
                      // HalfStepIndicator(index: 5, totalSteps: 10),
                      24.verticalSpace,
                    ],
                  );
                },
              ),
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: KeyboardToolbar(inBottomNavigationBar: true, 
                focusNodes: [
                  firstnameFocusNode,
                  surnameFocusNode,
                  emailFocusNode,
                  phoneFocusNode,
                ],
                doneLabel: AppLocalizations.of(context).emergencyContactSave,
              ),
            ),
        ],
      ),
    );
  }
}
