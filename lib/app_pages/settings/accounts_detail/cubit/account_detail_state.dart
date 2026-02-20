import 'package:rypm_app/models/me_model.dart';
import 'package:rypm_app/models/tenant_account/email_history_model.dart';
import 'package:rypm_app/models/tenant_account/phone_history_model.dart';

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

  /// Phone field state (for change phone / recovery phone input)
  final String phoneNumber;
  final String countryCode;
  final String countryISOCode;
  final String? phoneErrorText;
  final bool isPhoneButtonEnabled;

  /// Recovery phone field state
  final String recoveryPhoneNumber;
  final String recoveryCountryCode;
  final String recoveryCountryISOCode;
  final String? recoveryPhoneErrorText;
  final bool isRecoveryPhoneButtonEnabled;

  /// Recovery phone feature & status from API
  final bool  recoveryPhoneEnabled;
  final String? recoveryPhoneNumberFromApi;

  /// Phone / recovery phone history
  final PhoneHistoryModel? phoneHistory;
  final List<PhoneHistoryItem>? recoveryPhoneHistory;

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
    this.phoneNumber = '',
    this.countryCode = '',
    this.countryISOCode = 'CA',
    this.phoneErrorText,
    this.isPhoneButtonEnabled = false,
    this.recoveryPhoneNumber = '',
    this.recoveryCountryCode = '',
    this.recoveryCountryISOCode = 'CA',
    this.recoveryPhoneErrorText,
    this.isRecoveryPhoneButtonEnabled = false,
    this.recoveryPhoneEnabled = false,
    this.recoveryPhoneNumberFromApi,
    this.phoneHistory,
    this.recoveryPhoneHistory,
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
    String? phoneNumber,
    String? countryCode,
    String? countryISOCode,
    String? phoneErrorText,
    bool? isPhoneButtonEnabled,
    String? recoveryPhoneNumber,
    String? recoveryCountryCode,
    String? recoveryCountryISOCode,
    String? recoveryPhoneErrorText,
    bool? isRecoveryPhoneButtonEnabled,
    bool? recoveryPhoneEnabled,
    String? recoveryPhoneNumberFromApi,
    PhoneHistoryModel? phoneHistory,
    List<PhoneHistoryItem>? recoveryPhoneHistory,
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
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      countryISOCode: countryISOCode ?? this.countryISOCode,
      phoneErrorText: phoneErrorText,
      isPhoneButtonEnabled: isPhoneButtonEnabled ?? this.isPhoneButtonEnabled,
      recoveryPhoneNumber:
          recoveryPhoneNumber ?? this.recoveryPhoneNumber,
      recoveryCountryCode:
          recoveryCountryCode ?? this.recoveryCountryCode,
      recoveryCountryISOCode:
          recoveryCountryISOCode ?? this.recoveryCountryISOCode,
      recoveryPhoneErrorText: recoveryPhoneErrorText,
      isRecoveryPhoneButtonEnabled:
          isRecoveryPhoneButtonEnabled ?? this.isRecoveryPhoneButtonEnabled,
      recoveryPhoneEnabled:
          recoveryPhoneEnabled ?? this.recoveryPhoneEnabled,
      recoveryPhoneNumberFromApi:
          recoveryPhoneNumberFromApi ?? this.recoveryPhoneNumberFromApi,
      phoneHistory: phoneHistory ?? this.phoneHistory,
      recoveryPhoneHistory:
          recoveryPhoneHistory ?? this.recoveryPhoneHistory,
    );
  }
}
