import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/api_service/account_details.dart';
import '../../../models/account_details/account_information_model.dart';
import '../../../models/account_details/emergency_contact_model.dart';
import '../../account_details/cubit/account_details_cubit.dart';
import 'emergency_contact_state.dart';

class EmergencyContactCubit extends Cubit<EmergencyContactState> {
  EmergencyContactCubit() : super(EmergencyContactState.initial());

  void init() {
    emit(EmergencyContactState.initial());
  }

  void autoFillContactData(EmergencyContact? referenceData) {
    if (referenceData == null) return;

    emit(
      state.copyWith(
        firstName:
            referenceData.firstName?.isNotEmpty == true
                ? referenceData.firstName
                : state.firstName,
        surname:
            referenceData.lastName?.isNotEmpty ==
                    true // Map lastName to surname
                ? referenceData.lastName
                : state.surname,
        email:
            referenceData.email?.isNotEmpty == true
                ? referenceData.email
                : state.email,
        phoneNumber:
            referenceData.mobileNumber?.isNotEmpty == true
                ? referenceData.mobileNumber
                : state.phoneNumber,
        relationship:
            referenceData.relationship?.isNotEmpty == true
                ? referenceData.relationship
                : state.relationship,
      ),
    );
  }

  void onFirstNameChanged(String? value) {
    emit(state.copyWith(firstName: value?.trim()));
  }

  void onSurnameChanged(String? value) {
    emit(state.copyWith(surname: value?.trim()));
  }

  void onEmailChanged(String email) {
    final isValid = _isValidEmail(email);
    emit(state.copyWith(email: email.trim(), isEmailValid: isValid));
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  void onPhoneChanged({
    required String countryCode,
    required String number,
    required bool isButtonEnabled,
    String? showError,
  }) {
    emit(
      state.copyWith(
        phoneCountryCode: countryCode,
        phoneNumber: number.trim(),
        isPhoneValid: isButtonEnabled,
        phoneError: showError,
      ),
    );
  }

  void onRelationshipChanged(String? value) {
    emit(state.copyWith(relationship: value?.trim()));
  }

  void onTimeKnownChanged(String? value) {
    emit(state.copyWith(timeKnown: value?.trim()));
  }

  Future<void> saveEmergencyContactData(BuildContext context) async {
    try {
      emit(state.copyWith(isLoading: true));

      final data = EmergencyContactData(
        firstName: state.firstName,
        lastName: state.surname,
        email: state.email,
        mobileNumber: state.phoneNumber,
        relationship: state.relationship,
        timeKnown: state.timeKnown, // map -> time_known
      );

      final model = EmergencyContactModel(
        type: "EMERGENCY_CONTACT",
        data: data,
      );

      log("Saving emergency contact: ${model.toJson()}");

      final response = await AccountDetailsService.saveEmergencyContactDetails(
        model,
      );

      if (response != null && response.success == true) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        context.read<AccountDetailsCubit>().saveEmergencyTimeKnown(state.timeKnown);

        log("Emergency contact saved successfully: ${response.message}");
      } else {
        log("Failed to save emergency contact: ${response?.message}");
      }
    } catch (e) {
      log("Error saving emergency contact: $e");
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  void onNextButtonPressed(BuildContext context) {
    saveEmergencyContactData(context).then((_) {
      Navigator.pop(context);
      // NavigationService.navigateTo(AppRoutes.vehiclesView);
    });
  }

  bool isFormValid() {
    return state.firstName?.isNotEmpty == true &&
        state.surname?.isNotEmpty == true &&
        state.email?.isNotEmpty == true &&
        state.isEmailValid == true &&
        state.phoneNumber?.isNotEmpty == true &&
        state.isPhoneValid == true &&
        state.relationship?.isNotEmpty == true &&
        state.timeKnown?.isNotEmpty == true;
  }
}
