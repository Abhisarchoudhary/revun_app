import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/references/cubit/references_state.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

import '../../../api/api_service/account_details.dart';
import '../../../models/account_details/account_information_model.dart';
import '../../../models/account_details/refereance_model.dart';
import '../../account_details/cubit/account_details_cubit.dart';

class ReferencesCubit extends Cubit<ReferencesState> {
  ReferencesCubit() : super(ReferencesState.initial());

  void init() {
    emit(ReferencesState.initial());
  }

  void autoFillReferenceData(Reference? referenceData) {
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
    final trimmedValue = value?.trim();
    emit(state.copyWith(firstName: trimmedValue));
  }

  void onSurnameChanged(String? value) {
    final trimmedValue = value?.trim();
    emit(state.copyWith(surname: trimmedValue));
  }

  void onEmailChanged(String email) {
    final trimmedEmail = email.trim();
    final isValid =
        trimmedEmail.isNotEmpty ? _isValidEmail(trimmedEmail) : false;
    emit(
      state.copyWith(
        email: trimmedEmail.isNotEmpty ? trimmedEmail : null,
        isEmailValid: isValid,
      ),
    );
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
    final trimmedNumber = number.trim();
    emit(
      state.copyWith(
        phoneCountryCode: countryCode,
        phoneNumber: trimmedNumber,
        isPhoneValid: isButtonEnabled && trimmedNumber.isNotEmpty,
        phoneError: showError,
      ),
    );
  }

  void onRelationshipChanged(String? value) {
    final trimmedValue = value?.trim();
    emit(state.copyWith(relationship: trimmedValue));
  }

  void onTimeKnownChanged(String? value) {
    emit(state.copyWith(timeKnown: value?.trim()));
  }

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

  void showFirstNameError() {
    emit(state.copyWith(showFirstNameError: true));
  }

  void clearFirstNameError() {
    emit(state.copyWith(showFirstNameError: false));
  }

  void showSurnameError() {
    emit(state.copyWith(showSurnameError: true));
  }

  void clearSurnameError() {
    emit(state.copyWith(showSurnameError: false));
  }

  void showRelationshipError() {
    emit(state.copyWith(showRelationshipError: true));
  }

  void clearRelationshipError() {
    emit(state.copyWith(showRelationshipError: false));
  }

  Future<void> _saveReferenceData(BuildContext context) async {
    try {
      // Build ReferenceData from state
      final data = ReferenceData(
        firstName: state.firstName,
        lastName: state.surname, // map surname -> last_name
        email: state.email,
        mobileNumber: state.phoneNumber,
        relationship: state.relationship,
        timeKnown: state.timeKnown, // map -> time_known
      );

      // Build ReferenceModel
      final model = ReferenceModel(type: "REFERENCES", data: data);

      log('Saving reference data: ${model.toJson()}');

      // Call the same API service
      final response = await AccountDetailsService.saveReferenceDetails(model);
      print("------------${response!.statusCode}---${response.data}");
      if (response != null) {
        if (response.success == true) {
          context.read<AccountDetailsCubit>().fetchAccountInformation();
          context.read<AccountDetailsCubit>().saveReferenceTimeKnown(state.timeKnown);

          log('Reference saved successfully: ${response.message}');
        } else {
          log('Failed to save reference: ${response.message}');
        }
      } else {
        log('No response from API');
      }
    } catch (e) {
      log('Error saving reference: $e');
    }
  }

  void onNextButtonPressed(BuildContext context) {
    // You can perform validation or API logic here
    emit(state.copyWith(isLoading: true));

    // First save the data via API
    _saveReferenceData(context).then((_) {
      // Set loading state to false
      emit(state.copyWith(isLoading: false));

      // Navigate to next step after API call
      Navigator.pop(context);
      // NavigationService.navigateTo(AppRoutes.emergencyContactView);
    });
  }
}
