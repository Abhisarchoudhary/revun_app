import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/auth_services.dart';
import 'package:rypm_app/api/api_service/tenant_account_service.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:rypm_app/models/tenant_account/email_history_model.dart';
import 'package:rypm_app/models/tenant_account/phone_history_model.dart';
import 'package:rypm_app/models/tenant_account/recovery_phone_status_model.dart';

class AccountDetailCubit extends Cubit<AccountDetailState> {
  AccountDetailCubit() : super(AccountDetailState());

  Timer? _resendTimer;

  /// Used for resend change-phone OTP (cleared after verify)
  String? _lastChangePhonePassword;

  String formatPhoneNumber(String phoneNumber) {
    return phoneNumber.replaceAll(RegExp(r'\D'), '');
  }

  void onPhoneChanged({
    required String phoneNumber,
    required String countryCode,
    required String countryISOCode,
    required bool isButtonEnabled,
    String? showError,
  }) {
    emit(
      state.copyWith(
        phoneNumber: phoneNumber,
        countryCode: countryCode,
        countryISOCode: countryISOCode,
        isPhoneButtonEnabled: isButtonEnabled,
        phoneErrorText: showError,
      ),
    );
  }

  void onRecoveryPhoneChanged({
    required String phoneNumber,
    required String countryCode,
    required String countryISOCode,
    required bool isButtonEnabled,
    String? showError,
  }) {
    emit(
      state.copyWith(
        recoveryPhoneNumber: phoneNumber,
        recoveryCountryCode: countryCode,
        recoveryCountryISOCode: countryISOCode,
        isRecoveryPhoneButtonEnabled: isButtonEnabled,
        recoveryPhoneErrorText: showError,
      ),
    );
  }

  Future<void> fetchAccountData() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await AuthServices.getMe();
      if (response != null && response.data != null) {
        emit(state.copyWith(userData: response.data, isLoading: false));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      rethrow;
    }
  }

  Future<void> fetchEmailHistory() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await TenantAccountService.getEmailHistory();
      if (response != null) {
        final data = (response['data'] ?? response) as Map<String, dynamic>?;
        if (data != null) {
          final history = data['history'] as List<dynamic>? ?? [];
          final currentEmail = data['current_email'] as String?;
          emit(
            state.copyWith(
              isLoading: false,
              emailHistory: EmailHistoryModel(
                currentEmail: currentEmail,
                history:
                    history
                        .map(
                          (e) => EmailHistoryItem.fromJson(
                            e as Map<String, dynamic>,
                          ),
                        )
                        .toList(),
              ),
            ),
          );
        }
      }
    } catch (_) {}
  }

  void setOtpButtonEnabled(bool enabled) {
    emit(state.copyWith(isOtpButtonEnabled: enabled));
  }

  void startResendOtpTimer() {
    _resendTimer?.cancel();
    emit(
      state.copyWith(
        resendTimerSeconds: 60,
        isResendButtonEnabled: false,
        otpMessage: null,
      ),
    );
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = state.resendTimerSeconds - 1;
      if (seconds <= 0) {
        timer.cancel();
        emit(
          state.copyWith(resendTimerSeconds: 0, isResendButtonEnabled: true),
        );
      } else {
        emit(state.copyWith(resendTimerSeconds: seconds));
      }
    });
  }

  void setNewEmailForChange(String email) {
    emit(state.copyWith(newEmailForChange: email));
  }

  Future<bool> sendChangeEmailOtp(String newEmail) async {
    emit(state.copyWith(isSendOtpLoading: true, otpMessage: null));
    try {
      final response = await TenantAccountService.sendChangeEmailOtp(newEmail);
      if (response != null) {
        emit(
          state.copyWith(isSendOtpLoading: false, newEmailForChange: newEmail),
        );
        startResendOtpTimer();
        return true;
      } else {
        final message =
            response?['message'] as String? ??
            'Failed to send OTP. Please try again.';
        emit(state.copyWith(isSendOtpLoading: false, otpMessage: message));
        return false;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isSendOtpLoading: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> verifyChangeEmailOtp(String otp, String newEmail) async {
    emit(state.copyWith(isLoadingVerify: true, otpMessage: null));
    try {
      final response = await TenantAccountService.verifyChangeEmailOtp(
        otp: otp,
        newEmail: newEmail,
      );
      if (response != null) {
        emit(
          state.copyWith(
            isLoadingVerify: false,
            newEmailForChange: null,
            otpMessage: null,
          ),
        );
        _resendTimer?.cancel();
        await fetchAccountData();
        await fetchEmailHistory();
        return true;
      } else {
        final message =
            response?['message'] as String? ?? 'Invalid OTP. Please try again.';
        emit(state.copyWith(isLoadingVerify: false, otpMessage: message));
        return false;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingVerify: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> resendChangeEmailOtp(String newEmail) async {
    return sendChangeEmailOtp(newEmail);
  }

  /// --- Change registered phone number ---
  Future<bool> sendChangePhoneOtp({
    required String password,
    required String newPhoneNumber,
    required String countryCode,
    required String countryIsoCode,
  }) async {
    emit(state.copyWith(isSendOtpLoading: true, otpMessage: null));
    _lastChangePhonePassword = password;
    try {
      final fullNumber = countryCode + formatPhoneNumber(newPhoneNumber);
      final response = await TenantAccountService.sendChangePhoneOtp(
        password: password,
        newPhoneNumber: fullNumber,
        countryCode: countryCode,
        countryIsoCode: countryIsoCode,
      );
      if (response != null && response['success'] == true) {
        emit(state.copyWith(isSendOtpLoading: false));
        startResendOtpTimer();
        return true;
      }
      final message =
          response?['message'] as String? ??
          'Failed to send OTP. Please try again.';
      emit(state.copyWith(isSendOtpLoading: false, otpMessage: message));
      return false;
    } catch (e) {
      debugPrint('sendChangePhoneOtp error: $e');
      emit(
        state.copyWith(
          isSendOtpLoading: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> verifyChangePhoneOtp(String otp, String newPhoneNumber, String countryCode, String countryIsoCode) async {
    emit(state.copyWith(isLoadingVerify: true, otpMessage: null));
    try {
      final fullNumber = state.countryCode + formatPhoneNumber(newPhoneNumber);
      final response = await TenantAccountService.verifyChangePhoneOtp(
        otp: otp,
        newPhoneNumber: fullNumber,
        countryCode: state.countryCode,
        countryIsoCode: state.countryISOCode,
      );
      if (response != null && response['success'] == true) {
        _lastChangePhonePassword = null;
        emit(state.copyWith(isLoadingVerify: false, otpMessage: null));
        _resendTimer?.cancel();
        await fetchAccountData();
        await fetchPhoneHistory();
        return true;
      }
      final message =
          response?['message'] as String? ?? 'Invalid OTP. Please try again.';
      emit(state.copyWith(isLoadingVerify: false, otpMessage: message));
      return false;
    } catch (e) {
      debugPrint('verifyChangePhoneOtp error: $e');
      emit(
        state.copyWith(
          isLoadingVerify: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> resendChangePhoneOtp() async {
    if (_lastChangePhonePassword == null) return false;
    return sendChangePhoneOtp(
      password: _lastChangePhonePassword!,
      newPhoneNumber: state.phoneNumber,
      countryCode: state.countryCode,
      countryIsoCode: state.countryISOCode,
    );
  }

  /// --- Recovery phone ---
  Future<void> fetchRecoveryPhoneStatus() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await TenantAccountService.getRecoveryPhoneStatus();
      print('response----- $response');
      if (response != null) {
        final model = RecoveryPhoneStatusModel.fromJson(response);
        print('model.enabled----- ${model.enabled}');
        emit(
          state.copyWith(
            isLoading: false,
            recoveryPhoneEnabled: model.enabled,
            recoveryPhoneNumberFromApi: model.recoveryPhoneNumber,
          ),
        );
      }
    } catch (_) {}
  }

  Future<bool> toggleRecoveryPhone(bool enabled) async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await TenantAccountService.toggleRecoveryPhone(enabled);
      print('response---++++-- $response');

      if (response != null && response['success'] == true) {
        final model = RecoveryPhoneStatusModel.fromJson(response);
        emit(state.copyWith(recoveryPhoneEnabled: model.enabled));
        // await fetchRecoveryPhoneStatus();

        emit(state.copyWith(isLoading: false));
        return true;
      }
      emit(state.copyWith(isLoading: false));
      return false;
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  Future<bool> sendChangeRecoveryPhoneOtp(
    String recoveryPhoneNumber,
    String recoveryCountryCode,
    String recoveryCountryISOCode,
  ) async {
    emit(state.copyWith(isSendOtpLoading: true, otpMessage: null));
    try {
      final fullNumber =
          state.recoveryCountryCode +
          formatPhoneNumber(state.recoveryPhoneNumber);
      final response = await TenantAccountService.sendChangeRecoveryPhoneOtp(
        newRecoveryPhone: fullNumber,
        recoveryCountryCode: state.recoveryCountryCode,
        recoveryCountryIsoCode: state.recoveryCountryISOCode,
      );
      if (response != null && response['success'] == true) {
        emit(state.copyWith(isSendOtpLoading: false));
        startResendOtpTimer();
        return true;
      }
      final message =
          response?['message'] as String? ??
          'Failed to send OTP. Please try again.';
      emit(state.copyWith(isSendOtpLoading: false, otpMessage: message));
      return false;
    } catch (e) {
      debugPrint('sendChangeRecoveryPhoneOtp error: $e');
      emit(
        state.copyWith(
          isSendOtpLoading: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> verifyChangeRecoveryPhoneOtp(
    String otp,
    String recoveryPhoneNumber,
    String recoveryCountryCode,
    String recoveryCountryISOCode,
  ) async {
    emit(state.copyWith(isLoadingVerify: true, otpMessage: null));
    try {
      final fullNumber =
          state.recoveryCountryCode +
          formatPhoneNumber(state.recoveryPhoneNumber);
      final response = await TenantAccountService.verifyChangeRecoveryPhoneOtp(
        otp: otp,
        newRecoveryPhone: fullNumber,
        recoveryCountryCode: state.recoveryCountryCode,
        recoveryCountryIsoCode: state.recoveryCountryISOCode,
      );
      if (response != null && response['success'] == true) {
        emit(state.copyWith(isLoadingVerify: false, otpMessage: null));
        _resendTimer?.cancel();
        await fetchAccountData();
        await fetchRecoveryPhoneStatus();
        await fetchRecoveryPhoneHistory();
        return true;
      }
      final message =
          response?['message'] as String? ?? 'Invalid OTP. Please try again.';
      emit(state.copyWith(isLoadingVerify: false, otpMessage: message));
      return false;
    } catch (e) {
      debugPrint('verifyChangeRecoveryPhoneOtp error: $e');
      emit(
        state.copyWith(
          isLoadingVerify: false,
          otpMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> resendChangeRecoveryPhoneOtp(String recoveryPhoneNumber, String recoveryCountryCode, String recoveryCountryISOCode) async {
    return sendChangeRecoveryPhoneOtp(state.recoveryPhoneNumber, state.recoveryCountryCode, state.recoveryCountryISOCode);
  }

  Future<void> fetchPhoneHistory() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await TenantAccountService.getPhoneHistory();
      if (response != null) {
        final model = PhoneHistoryModel.fromJson(response);
        emit(state.copyWith(phoneHistory: model, isLoading: false));
      }
    } catch (_) {}
  }

  Future<void> fetchRecoveryPhoneHistory() async {
    try {
      final response = await TenantAccountService.getRecoveryPhoneHistory();
      if (response != null) {
        final data = response['data'] ?? response;
        if (data is Map<String, dynamic>) {
          final list = data['history'] as List<dynamic>? ?? [];
          final items =
              list
                  .map(
                    (e) => PhoneHistoryItem.fromJson(e as Map<String, dynamic>),
                  )
                  .toList();
          emit(state.copyWith(recoveryPhoneHistory: items));
        }
      }
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
