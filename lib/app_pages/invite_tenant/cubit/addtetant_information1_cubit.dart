import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/account_details.dart';
import 'package:rypm_app/app_pages/invite_tenant/cubit/addtetant_information1_state.dart';
import 'package:rypm_app/models/account_details/personal_information_step1_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/utils/constants.dart' as constants;
import 'package:rypm_app/utils/navigation.dart';

import '../../personal_information/cubit/personal_information_state.dart' hide ErrorMessage;

class AddTenantPersonalInformation1Cubit
    extends Cubit<AddTenantPersonalInformation1State> {
  AddTenantPersonalInformation1Cubit()
      : super( AddTenantPersonalInformation1State());

  void init() {
    emit(AddTenantPersonalInformation1State());
  }

  void onFirstNameChanged(String firstName) {
    emit(state.copyWith(firstName: firstName));
  }

  void onMiddleNameChanged(String middleName) {
    emit(state.copyWith(middleName: middleName));
  }

  void onSurnameChanged(String surname) {
    emit(state.copyWith(surname: surname));
  }

  void onEmailChanged(String email) {
    emit(state.copyWith(email: email));
  }

  void onPhoneChanged({
    required String countryCode,
    required String phone,
    String? showError,
  }) {
    emit(state.copyWith(countryCode: countryCode, phone: phone));
  }


  /// Set loading state
  void setLoading(bool isLoading) {
    emit(state.copyWith(isLoading: isLoading));
  }

  /// Save tenant information data via API
  Future<bool> _saveTenantInformation() async {
    try {
      // Create the data object with tenant values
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
        type: "TENANT_INFORMATION",
        data: data,
      );

      log('Saving tenant information: ${model.toJson()}');

      // Call the API service
      final response = await AccountDetailsService.getAccountDetails(model);

      if (response != null && response.success == true) {
        log('Tenant information saved successfully: ${response.message}');
        return true;
      } else {
        log('Failed to save tenant information: ${response?.message}');
        return false;
      }
    } catch (e) {
      log('Error saving tenant information: $e');
      return false;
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
    if (state.middleName == null || state.middleName!.isEmpty) {
      middleNameError = ErrorMessage(true, "Middle name is required");
    } else {
      middleNameError = null;
    }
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

  bool _isValidPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    // Check if it has at least 10 digits
    return digitsOnly.length >= 10;
  }

  // In your AddTenantPersonalInformation1Cubit

  // void onEmailChanged(String value) {
  //   emit(state.copyWith(
  //     email: value,
  //     emailError: value.isEmpty
  //         ? ErrorMessage(true, "Email is required")
  //         : !isValidEmail(value)
  //         ? ErrorMessage(true, "Enter a valid email")
  //         : null,
  //   ));
  // }



  bool get isFormValid {
    return state.firstName != null &&
        state.firstName!.isNotEmpty &&
        state.surname != null &&
        state.surname!.isNotEmpty &&
        state.email != null &&
        state.email!.isNotEmpty &&
        isValidEmail(state.email!) &&
        state.countryCode != null &&
        state.countryCode!.isNotEmpty &&
        state.phone != null &&
        state.phone!.isNotEmpty &&
        _isValidPhoneNumber(state.phone!) &&
        state.firstNameError == null &&
        state.surnameError == null &&
        state.emailError == null &&
        state.phoneError == null;
  }
}

bool isValidEmail(String email) {
  final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
  return emailRegex.hasMatch(email);
}