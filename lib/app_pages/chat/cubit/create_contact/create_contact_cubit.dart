import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'create_contact_state.dart';

class CreateContactCubit extends Cubit<CreateContactState> {
  CreateContactCubit() : super(const CreateContactState());

  void onFirstNameChanged(String value) {
    emit(state.copyWith(firstName: value.trim()));
  }

  void onLastNameChanged(String value) {
    emit(state.copyWith(lastName: value.trim()));
  }

  void onPhoneChanged({
    required String countryCode,
    required String number,
    required bool isValid,
    String? error,
  }) {
    emit(state.copyWith(
      phoneCountryCode: countryCode,
      phoneNumber: number.trim(),
      isPhoneValid: isValid,
      phoneError: error,
    ));
  }

  void onSyncToPhoneChanged(bool value) {
    emit(state.copyWith(syncToPhone: value));
  }

  Future<void> addContact() async {
    if (!state.isFormValid) return;

    emit(state.copyWith(isLoading: true));

    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));

      log('Contact added: ${state.firstName} ${state.lastName}, '
          '${state.phoneCountryCode} ${state.phoneNumber}, '
          'syncToPhone: ${state.syncToPhone}');

      emit(state.copyWith(isLoading: false));
    } catch (e) {
      log('Error adding contact: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> addViaQrCode() async {
    // TODO: Implement QR code scanning
    log('Add via QR code tapped');
  }
}
