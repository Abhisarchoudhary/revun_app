import 'package:rypm_app/models/settings/privacy_security_settings.dart';
import 'package:rypm_app/models/settings/session_model.dart';

class LoginActivityState {
  List<Session>? sessions;
  bool isLoading;
  String? errorMessage;
  bool? logoutAllSuccess;
  bool? logoutSingleSuccess;

  /// Privacy & security settings (for Privacy & security screen)
  PrivacySecuritySettingsData? privacySettings;

  LoginActivityState({
    this.sessions,
    this.isLoading = false,
    this.errorMessage,
    this.logoutAllSuccess,
    this.logoutSingleSuccess,
    this.privacySettings,
  });

  LoginActivityState copyWith({
    List<Session>? sessions,
    bool? isLoading,
    String? errorMessage,
    bool? logoutAllSuccess,
    bool? logoutSingleSuccess,
    PrivacySecuritySettingsData? privacySettings,
  }) {
    return LoginActivityState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      logoutAllSuccess: logoutAllSuccess ?? this.logoutAllSuccess,
      logoutSingleSuccess: logoutSingleSuccess ?? this.logoutSingleSuccess,
      privacySettings: privacySettings ?? this.privacySettings,
    );
  }
}
