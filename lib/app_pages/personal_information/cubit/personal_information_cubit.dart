import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/singlekey_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/schedule_tour/widgets/screening_webview_page.dart';
import 'package:revun/models/account_details/personal_information_step1_model.dart';
import 'package:revun/models/account_details/personal_information_step2_model.dart';
import 'package:revun/models/account_details/account_information_model.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/navigation.dart';
import '../../account_details/cubit/account_details_cubit.dart';
import 'personal_information_state.dart';

List<String> genderList = ['Male', 'Female', 'Prefer not to mention', 'Other'];
List<String> maritalStatusList = [
  'Single',
  'Married',
  'Divorced',
  'Widowed',
  'Separated',
  'Common-Law',
  'Prefer Not To Say',
];
List<String> creditScoreList = [
  "350 - 399",
  "400 - 449",
  "450 - 499",
  "500 - 549",
  "550 - 599",
  "600 - 649",
  "650 - 699",
  "700 - 749",
  "750 - 799",
  "800+",
];
List<String> governmentIdList = [
  "Canadian Citizenship Card with photo",
  "Driver's License",
  "Passport",
  "Canadian Permanent Resident Card with signature",
  "Confirmation of Permanent Resident (IMM 5292)",
  "Employment Authorization/Work Permit (IMM 1442)",
  "Record of Landing (IMM 1000)",
  "Report Pursuant to the Immigration and Refugee Protection Act (IMM 1442)",
  "Secure Certificate of Indian Status Card",
  "Student Authorization/Study Permit (IMM 1442)",
  "Visitor Record (IMM 1442)",
];

class PersonalInformationCubit extends Cubit<PersonalInformationState> {
  PersonalInformationCubit() : super(PersonalInformationState());
  void init() {
    // Only initialize lists if they're not already set, preserve existing data
    emit(
      state.copyWith(
        genderList: state.genderList ?? genderList,
        maritalStatusList: state.maritalStatusList ?? maritalStatusList,
        creditScoreList: state.creditScoreList ?? creditScoreList,
        governmentIdList: state.governmentIdList ?? governmentIdList,
      ),
    );
    // Load credit score options from API
    _loadCreditScoreOptions();
  }

  Future<void> _loadCreditScoreOptions() async {
    try {
      final options = await AccountDetailsService.getCreditScoreOptions();
      if (options != null) {
        emit(state.copyWith(creditScoreList: options));
      }
    } catch (e) {}
  }

  void onPhoneChanged({
    required String countryCode,
    required String phone,
    String? showError,
  }) {
    // Validate phone and set showPhoneError flag like References page
    final trimmedPhone = phone.trim();
    final trimmedCountryCode = countryCode.trim();
    final isValid =
        trimmedPhone.isNotEmpty
            ? constants.isValidPhoneNumber(trimmedPhone)
            : false;

    emit(
      state.copyWith(
        countryCode: trimmedCountryCode.isEmpty ? null : trimmedCountryCode,
        phone:
            trimmedPhone.isEmpty
                ? null
                : trimmedPhone, // Convert empty to null for consistency
        showPhoneError: trimmedPhone.isNotEmpty && !isValid,
      ),
    );
  }

  void onFirstNameChanged(String firstName) {
    // Clear error if field becomes valid or empty
    ErrorMessage? firstNameError = null;
    if (firstName.isNotEmpty) {
      // Field has content, clear any existing error
      firstNameError = null;
    } else {
      // Field is empty, clear any existing error (let required validation handle empty fields)
      firstNameError = null;
    }

    emit(state.copyWith(firstName: firstName, firstNameError: firstNameError));
  }

  void onMiddleNameChanged(String middleName) {
    // Clear error if field becomes valid or empty
    ErrorMessage? middleNameError = null;
    if (middleName.isNotEmpty) {
      // Field has content, clear any existing error
      middleNameError = null;
    } else {
      // Field is empty, clear any existing error (let required validation handle empty fields)
      middleNameError = null;
    }

    emit(
      state.copyWith(middleName: middleName, middleNameError: middleNameError),
    );
  }

  void onSurnameChanged(String surname) {
    // Clear error if field becomes valid or empty
    ErrorMessage? surnameError = null;
    if (surname.isNotEmpty) {
      // Field has content, clear any existing error
      surnameError = null;
    } else {
      // Field is empty, clear any existing error (let required validation handle empty fields)
      surnameError = null;
    }

    emit(state.copyWith(surname: surname, surnameError: surnameError));
  }

  void onEmailChanged(String email) {
    // Validate email and set showEmailError flag like References page
    final trimmedEmail = email.trim();
    final isValid =
        trimmedEmail.isNotEmpty ? isValidEmail(trimmedEmail) : false;

    emit(
      state.copyWith(
        email:
            trimmedEmail.isEmpty
                ? null
                : trimmedEmail, // Convert empty to null for consistency
        showEmailError: trimmedEmail.isNotEmpty && !isValid,
      ),
    );
  }

  void selectGender(String? value) {
    emit(state.copyWith(selectedGender: value));
  }

  void selectMaritalStatus(String? value) {
    emit(state.copyWith(selectedMaritalStatus: value));
  }

  void selectCreditScore(String? value) {
    emit(state.copyWith(selectedCreditScore: value));
  }

  void onGovernmentIdChanged(String value) {
    emit(state.copyWith(governmentId: value));
  }

  void onSocialInsuranceNumberChanged(String value) {
    emit(state.copyWith(socialInsuranceNumber: value));
  }

  void onGovernmentIdNameChanged(String? value) {
    emit(state.copyWith(governmentIdName: value));
  }

  void onDateOfBirthChanged(DateTime? value) {
    emit(state.copyWith(dateOfBirth: value));
  }

  /// Map numeric credit score to dropdown value
  String _mapCreditScoreToDropdownValue(String creditScore) {
    // Check if the creditScore is already in the correct format (e.g., "400 - 449")
    List<String> validRanges = [
      '350 - 399',
      '400 - 449',
      '450 - 499',
      '500 - 549',
      '550 - 599',
      '600 - 649',
      '650 - 699',
      '700 - 749',
      '750 - 799',
      '800+',
    ];

    if (validRanges.contains(creditScore)) {
      return creditScore; // Return as-is if it's already a valid range
    }

    // Try to parse as numeric value
    try {
      int score = int.parse(creditScore);
      if (score >= 800) {
        return '800+';
      } else if (score >= 750) {
        return '750 - 799';
      } else if (score >= 700) {
        return '700 - 749';
      } else if (score >= 650) {
        return '650 - 699';
      } else if (score >= 600) {
        return '600 - 649';
      } else if (score >= 550) {
        return '550 - 599';
      } else if (score >= 500) {
        return '500 - 549';
      } else if (score >= 450) {
        return '450 - 499';
      } else if (score >= 400) {
        return '400 - 449';
      } else if (score >= 350) {
        return '350 - 399';
      } else {
        return '350 - 399'; // Default to lowest range for scores below 350
      }
    } catch (e) {
      // If parsing fails, return the lowest range as default
      return '350 - 399';
    }
  }

  String _mapGovernmentIdNameToDropdownValue(String governmentIdName) {
    // Map API government ID names to dropdown values that exist in the list
    switch (governmentIdName.toLowerCase()) {
      case 'driver license':
      case 'drivers license':
      case 'driver\'s license':
      case 'driver\'s licence':
        return 'Driver\'s License';
      case 'passport':
        return 'Passport';
      case 'health card':
        return 'Health Card';
      case 'birth certificate':
        return 'Birth Certificate';
      case 'citizenship card':
        return 'Canadian Citizenship Card with photo';
      case 'permanent resident card':
        return 'Canadian Permanent Resident Card with signature';
      case 'work permit':
        return 'Employment Authorization/Work Permit (IMM 1442)';
      case 'study permit':
        return 'Student Authorization/Study Permit (IMM 1442)';
      case 'visitor record':
      case 'visitor record (imm 1442)':
        return 'Visitor Record (IMM 1442)';
      default:
        // If no mapping found, check if the value exists in the list
        if (governmentIdList.contains(governmentIdName)) {
          return governmentIdName;
        }
        // If not found, return the first item from the list as fallback
        String fallback =
            governmentIdList.isNotEmpty
                ? governmentIdList.first
                : governmentIdName;
        return fallback;
    }
  }

  /// Auto-fill personal information data from API response
  /// Only fills fields when current state values are null or empty
  void autoFillPersonalInformation(PersonalInformation? personalInfo) {
    if (personalInfo == null) return;

    // Auto-fill personal information from API data
    String? newMiddleName = personalInfo.middleName;

    emit(
      state.copyWith(
        firstName:
            personalInfo.firstName?.isNotEmpty == true
                ? personalInfo.firstName
                : state.firstName,
        middleName:
            newMiddleName?.isNotEmpty == true
                ? newMiddleName
                : state.middleName,
        surname:
            personalInfo.surName?.isNotEmpty == true
                ? personalInfo.surName
                : state.surname,
        email:
            personalInfo.email?.isNotEmpty == true
                ? personalInfo.email
                : state.email,
        phone:
            personalInfo.mobileNumber?.isNotEmpty == true
                ? personalInfo.mobileNumber
                : state.phone,
        countryCode:
            personalInfo.countryCode?.isNotEmpty == true
                ? personalInfo.countryCode
                : state.countryCode,
        selectedGender:
            personalInfo.gender?.isNotEmpty == true
                ? personalInfo.gender
                : state.selectedGender,
        selectedMaritalStatus:
            personalInfo.maritalStatus?.isNotEmpty == true
                ? personalInfo.maritalStatus
                : state.selectedMaritalStatus,
        selectedCreditScore: () {
          if (personalInfo.creditScore?.isNotEmpty == true) {
            final mappedValue = _mapCreditScoreToDropdownValue(
              personalInfo.creditScore!,
            );
            return mappedValue;
          } else {
            return null;
          }
        }(),
        governmentIdName: () {
          if (personalInfo.governmentIdName?.isNotEmpty == true) {
            final mappedValue = _mapGovernmentIdNameToDropdownValue(
              personalInfo.governmentIdName!,
            );
            return mappedValue;
          } else {
            return state.governmentIdName;
          }
        }(),
        governmentId:
            personalInfo.governmentIdNumber?.isNotEmpty == true
                ? personalInfo.governmentIdNumber
                : state.governmentId,
        socialInsuranceNumber:
            personalInfo.socialInsuranceNumber?.isNotEmpty == true
                ? personalInfo.socialInsuranceNumber
                : state.socialInsuranceNumber,
        dateOfBirth: () {
          final dobStr = personalInfo.dateOfBirth;
          if (dobStr != null && dobStr.isNotEmpty) {
            return DateTime.tryParse(dobStr) ?? state.dateOfBirth;
          }
          return state.dateOfBirth;
        }(),
      ),
    );
  }

  void onNextButton1Pressed(
    BuildContext context,
    bool showStepIndicator, {
    bool runNameVerification = true,
  }) {
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // Detect whether the name changed BEFORE saving — saving refreshes the
    // cached account data, after which the "original" name would already match
    // the new values. If the name changed, identity verification must run.
    final nameChanged = runNameVerification && _isNameChanged(context);

    // First save the data via API
    _savePersonalInformationStep1(context).then((_) async {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));

      // If the user changed their name, kick off identity verification
      // (SingleKey/Persona) before continuing to the next step.
      if (nameChanged && context.mounted) {
        await _startNameVerification(context);
      }

      if (!context.mounted) return;
      // Navigate to next step after API call
      NavigationService.navigateTo(
        AppRoutes.personalInformationView2,
        arguments: showStepIndicator,
      );
    });
  }

  /// Returns true when the entered name differs from the name currently saved
  /// on the account (first / middle / last). Email and phone are intentionally
  /// excluded — those can only be changed from Account Settings.
  bool _isNameChanged(BuildContext context) {
    final saved = context.read<AccountDetailsCubit>().getPersonalInformation();
    String norm(String? v) => (v ?? '').trim();
    return norm(state.firstName) != norm(saved?.firstName) ||
        norm(state.middleName) != norm(saved?.middleName) ||
        norm(state.surname) != norm(saved?.surName);
  }

  /// Starts a SingleKey screening and opens the returned tenant form URL in an
  /// in-app WebView so the user can complete identity verification.
  Future<void> _startNameVerification(BuildContext context) async {
    final response = await SingleKeyService.startScreening();
    final formUrl = response?.data?.tenantFormUrl;
    if (formUrl != null && formUrl.isNotEmpty && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) => ScreeningWebViewPage(
                url: formUrl,
                title:
                    AppLocalizations.of(context).personalInformationIdentityVerification,
                pollForCompletion: true,
              ),
        ),
      );
    }
  }

  /// Set loading state
  void setLoading(bool isLoading) {
    emit(state.copyWith(isLoading: isLoading));
  }

  /// Save personal information step 1 data via API
  Future<void> _savePersonalInformationStep1(BuildContext context) async {
    try {
      // Create the data object with first step values only
      final data = PersonalInformationData(
        firstName: state.firstName,
        middleName: state.middleName,
        surName: state.surname,
        email: state.email,
        mobileNumber: state.phone,
        countryCode: state.countryCode,
      );

      // Create the main model with type and data
      final model = PersonalInformationStep1Model(
        type: "PERSONAL_INFORMATION",
        data: data,
      );

      log('Saving personal information: ${model.toJson()}');

      // Call the API service
      final response = await AccountDetailsService.getAccountDetails(model);

      if (response != null) {
        if (response.success == true) {
          context.read<AccountDetailsCubit>().fetchAccountInformation();
          // Push the new name into shared state so the profile page and bottom
          // tab update immediately (same single source as the photo).
          context.read<AuthCubit>().setName(
            firstName: state.firstName,
            lastName: state.surname,
          );

          log('Personal information saved successfully: ${response.message}');
        } else {
          log('Failed to save personal information: ${response.message}');
        }
      } else {
        log('No response from API');
      }
    } catch (e) {
      log('Error saving personal information: $e');
    }
  }

  void checkFirstFormValidation() {
    ErrorMessage? firstNameError;
    ErrorMessage? middleNameError;
    ErrorMessage? surnameError;
    ErrorMessage? emailError;
    ErrorMessage? phoneError;
    if (state.firstName == null || state.firstName!.isEmpty) {
      firstNameError = ErrorMessage(true, "First name is required");
    } else {
      firstNameError = null;
    }
    middleNameError = null;
    if (state.surname == null || state.surname!.isEmpty) {
      surnameError = ErrorMessage(true, "Surname is required");
    } else {
      surnameError = null;
    }
    if (state.email == null || state.email!.isEmpty) {
      emailError = ErrorMessage(true, "Email is required");
    } else if (!isValidEmail(state.email!)) {
      emailError = ErrorMessage(true, "Invalid email format");
    } else {
      emailError = null;
    }
    if (state.countryCode == null || state.countryCode!.isEmpty) {
      phoneError = ErrorMessage(true, "Country code is required");
    } else {
      phoneError = null;
    }
    emit(
      state.copyWith(
        firstNameError: firstNameError,
        middleNameError: middleNameError,
        surnameError: surnameError,
        emailError: emailError,
        phoneError: phoneError,
      ),
    );
  }

  bool get isFirstFormValid {
    return state.firstName != null &&
        state.firstName!.isNotEmpty &&
        state.surname != null &&
        state.surname!.isNotEmpty &&
        state.email != null &&
        state.email!.isNotEmpty &&
        isValidEmail(state.email!) &&
        state.phone != null &&
        state.phone!.isNotEmpty &&
        constants.isValidPhoneNumber(state.phone!);
  }

  void onNextButton2Pressed(BuildContext context) {
    // Set loading state to true
    emit(state.copyWith(isLoading: true));

    // First save the step 2 data via API
    _savePersonalInformationStep2(context).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));

      // Navigate to next step after API call
      Navigator.of(context).pop();
      Navigator.of(context).pop();
      // NavigationService.navigateTo(AppRoutes.propertyStepOne);
    });
  }

  /// Save personal information step 2 data via API
  Future<void> _savePersonalInformationStep2(BuildContext context) async {
    try {
      // Create the data object with step 2 values
      final data = PersonalInformationStep2Data(
        gender: state.selectedGender,
        maritalStatus: state.selectedMaritalStatus,
        creditScore: state.selectedCreditScore,
        governmentIdName: state.governmentIdName,
        governmentIdNumber: state.governmentId,
        socialInsuranceNumber: state.socialInsuranceNumber,
        dateOfBirth: state.dateOfBirth?.toIso8601String().split('T').first,
      );

      // Create the main model with type and data
      final model = PersonalInformationStep2Model(
        type: "PERSONAL_INFORMATION",
        data: data,
      );

      log('Saving personal information step 2: ${model.toJson()}');

      // Call the API service
      final response = await AccountDetailsService.savePersonalInformationStep2(
        model,
      );

      if (response != null) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();

        log('Personal information step 2 saved successfully: $response');
      } else {
        log('Failed to save personal information step 2');
      }
    } catch (e) {
      log('Error saving personal information step 2: $e');
    }
  }

  void checkSecondFormValidation() {
    ErrorMessage? genderError;
    ErrorMessage? maritalStatusError;
    ErrorMessage? creditScoreError;
    ErrorMessage? governmentIdError;
    ErrorMessage? socialInsuranceNumberError;
    ErrorMessage? governmentIdNameError;

    if (state.selectedGender == null || state.selectedGender!.isEmpty) {
      genderError = ErrorMessage(true, "Gender is required");
    } else {
      genderError = null;
    }

    if (state.selectedMaritalStatus == null ||
        state.selectedMaritalStatus!.isEmpty) {
      maritalStatusError = ErrorMessage(true, "Marital status is required");
    } else {
      maritalStatusError = null;
    }

    if (state.selectedCreditScore == null ||
        state.selectedCreditScore!.isEmpty) {
      creditScoreError = ErrorMessage(true, "Credit score is required");
    } else {
      creditScoreError = null;
    }

    if (state.governmentId == null || state.governmentId!.isEmpty) {
      governmentIdError = ErrorMessage(true, "Government ID is required");
    } else {
      governmentIdError = null;
    }

    if (state.socialInsuranceNumber == null ||
        state.socialInsuranceNumber!.isEmpty) {
      socialInsuranceNumberError = ErrorMessage(
        true,
        "Social Insurance Number is required",
      );
    } else {
      socialInsuranceNumberError = null;
    }

    if (state.governmentIdName == null || state.governmentIdName!.isEmpty) {
      governmentIdNameError = ErrorMessage(
        true,
        "Government ID Name is required",
      );
    } else {
      governmentIdNameError = null;
    }

    emit(
      state.copyWith(
        genderError: genderError,
        maritalStatusError: maritalStatusError,
        creditScoreError: creditScoreError,
        governmentIdError: governmentIdError,
        socialInsuranceNumberError: socialInsuranceNumberError,
        governmentIdNameError: governmentIdNameError,
      ),
    );
  }

  bool get isSecondFormValid {
    // Check if Social Insurance Number has exactly 9 digits (remove spaces and formatting)
    bool isSocialInsuranceValid = false;
    if (state.socialInsuranceNumber != null &&
        state.socialInsuranceNumber!.isNotEmpty) {
      String cleanSIN = state.socialInsuranceNumber!.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      isSocialInsuranceValid = cleanSIN.length == 9;
    }

    return state.selectedGender != null &&
        state.selectedGender!.isNotEmpty &&
        state.selectedMaritalStatus != null &&
        state.selectedMaritalStatus!.isNotEmpty &&
        state.selectedCreditScore != null &&
        state.selectedCreditScore!.isNotEmpty &&
        state.governmentId != null &&
        state.governmentId!.isNotEmpty &&
        isSocialInsuranceValid &&
        state.governmentIdName != null &&
        state.governmentIdName!.isNotEmpty;
  }

  // Add show/clear error methods like References page
  void showEmailError() {
    emit(state.copyWith(showEmailError: true));
  }

  void clearEmailError() {
    emit(state.copyWith(showEmailError: false));
  }

  void showPhoneError() {
    emit(state.copyWith(showPhoneError: true));
  }

  void clearPhoneError() {
    emit(state.copyWith(showPhoneError: false));
  }
}

bool isValidEmail(String email) {
  final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
  return emailRegex.hasMatch(email);
}
