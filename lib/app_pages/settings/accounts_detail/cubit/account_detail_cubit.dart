import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/auth_services.dart';
import 'package:rypm_app/api/api_service/tenant_account_service.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:rypm_app/models/tenant_account/email_history_model.dart';

class AccountDetailCubit extends Cubit<AccountDetailState> {
  AccountDetailCubit() : super(AccountDetailState());

  Timer? _resendTimer;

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

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
