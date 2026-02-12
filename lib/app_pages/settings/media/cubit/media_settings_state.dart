import 'package:rypm_app/models/settings/media_settings.dart';

class MediaSettingsState {
  MediaSettingsData? settings;
  bool isLoading;
  String? errorMessage;

  MediaSettingsState({
    this.settings,
    this.isLoading = false,
    this.errorMessage,
  });

  MediaSettingsState copyWith({
    MediaSettingsData? settings,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MediaSettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
