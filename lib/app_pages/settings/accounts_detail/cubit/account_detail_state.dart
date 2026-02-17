import 'package:rypm_app/models/me_model.dart';
import 'package:rypm_app/models/tenant_account/email_history_model.dart';

class AccountDetailState {
  final bool isLoading;
  final MeData? userData;

  /// Email change OTP flow
  final String? newEmailForChange;
  final bool isOtpButtonEnabled;
  final int resendTimerSeconds;
  final bool isResendButtonEnabled;
  final bool isLoadingVerify;
  final bool isSendOtpLoading;
  final String? otpMessage;

  /// Email history
  final EmailHistoryModel? emailHistory;

  AccountDetailState({
    this.isLoading = false,
    this.userData,
    this.newEmailForChange,
    this.isOtpButtonEnabled = false,
    this.resendTimerSeconds = 0,
    this.isResendButtonEnabled = true,
    this.isLoadingVerify = false,
    this.isSendOtpLoading = false,
    this.otpMessage,
    this.emailHistory,
  });

  AccountDetailState copyWith({
    bool? isLoading,
    MeData? userData,
    String? newEmailForChange,
    bool? isOtpButtonEnabled,
    int? resendTimerSeconds,
    bool? isResendButtonEnabled,
    bool? isLoadingVerify,
    bool? isSendOtpLoading,
    String? otpMessage,
    EmailHistoryModel? emailHistory,
  }) {
    return AccountDetailState(
      isLoading: isLoading ?? this.isLoading,
      userData: userData ?? this.userData,
      newEmailForChange: newEmailForChange ?? this.newEmailForChange,
      isOtpButtonEnabled: isOtpButtonEnabled ?? this.isOtpButtonEnabled,
      resendTimerSeconds: resendTimerSeconds ?? this.resendTimerSeconds,
      isResendButtonEnabled: isResendButtonEnabled ?? this.isResendButtonEnabled,
      isLoadingVerify: isLoadingVerify ?? this.isLoadingVerify,
      isSendOtpLoading: isSendOtpLoading ?? this.isSendOtpLoading,
      otpMessage: otpMessage,
      emailHistory: emailHistory ?? this.emailHistory,
    );
  }
}
