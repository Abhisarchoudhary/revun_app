import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/settings_service.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';

class LoginActivityCubit extends Cubit<LoginActivityState> {
  LoginActivityCubit() : super(LoginActivityState());

  /// Fetch privacy & security settings from API
  Future<void> fetchPrivacySecuritySettings() async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      final response = await SettingsService.getPrivacySecuritySettings();

      if (response != null && response.data != null) {
        emit(
          state.copyWith(
            privacySettings: response.data,
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: response?.message ?? 'Failed to load privacy settings',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error loading privacy settings: $e',
        ),
      );
    }
  }

  /// Update privacy & security settings (PATCH partial)
  Future<bool> updatePrivacySecuritySettings(Map<String, dynamic> body) async {
    try {
      final response = await SettingsService.updatePrivacySecuritySettings(body);
      if (response != null && response.data != null) {
        emit(state.copyWith(privacySettings: response.data, errorMessage: null));
        return true;
      }
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to update: $e',
        ),
      );
    }
    return false;
  }

  /// Fetch active sessions from API
  Future<void> fetchSessions() async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      final response = await SettingsService.getSessions();

      if (response != null ) {
        emit(
          state.copyWith(
            sessions: response.data ?? [],
            isLoading: false,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            sessions: [],
            isLoading: false,
            errorMessage: response?.message ?? 'Failed to load sessions',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          sessions: [],
          isLoading: false,
          errorMessage: 'Error loading sessions: $e',
        ),
      );
    }
  }

  /// Remote logout a single session (device)
  Future<bool> logoutSession(String sessionId) async {
    try {
      final result = await SettingsService.deleteSession(sessionId);
      if (result != null) {
        final updated =
            state.sessions?.where((s) => s.id != sessionId).toList() ?? [];
        emit(
          state.copyWith(
            sessions: updated,
            logoutSingleSuccess: true,
            errorMessage: null,
          ),
        );
        return true;
      }
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to logout device: $e',
          logoutSingleSuccess: false,
        ),
      );
    }
    return false;
  }

  /// Logout all other devices (keep current). Refreshes session list after.
  Future<bool> logoutAllExceptCurrent() async {
    try {
      final result = await SettingsService.logoutAllExceptCurrent();
      if (result != null) {
        await fetchSessions();
        emit(state.copyWith(logoutAllSuccess: true, errorMessage: null));
        return true;
      }
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to logout other devices: $e',
          logoutAllSuccess: false,
        ),
      );
    }
    return false;
  }

  /// Logout current device (full logout). Caller should navigate to login / clear token.
  Future<bool> logoutCurrent() async {
    try {
      final result = await SettingsService.logoutCurrent();
      if (result != null) {
        emit(state.copyWith(sessions: [], logoutAllSuccess: true));
        return true;
      }
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to logout: $e',
          logoutAllSuccess: false,
        ),
      );
    }
    return false;
  }

  void clearLogoutFlags() {
    emit(state.copyWith(logoutAllSuccess: null, logoutSingleSuccess: null));
  }

  /// Clears error message and logout flags so the listener does not re-trigger
  /// (avoids listener→emit→listener loop that caused OOM).
  void clearErrorAndLogoutFlags() {
    emit(
      LoginActivityState(
        sessions: state.sessions,
        isLoading: state.isLoading,
        errorMessage: null,
        logoutAllSuccess: null,
        logoutSingleSuccess: null,
        privacySettings: state.privacySettings,
      ),
    );
  }
}
