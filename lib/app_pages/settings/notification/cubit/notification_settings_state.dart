import 'package:rypm_app/models/settings/notification.dart';

class NotificationSettingsState {
  NotificationSettingsData? settings;
  bool isLoading;
  String? errorMessage;

  NotificationSettingsState({
    this.settings,
    this.isLoading = false,
    this.errorMessage,
  });

  NotificationSettingsState copyWith({
    NotificationSettingsData? settings,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NotificationSettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
