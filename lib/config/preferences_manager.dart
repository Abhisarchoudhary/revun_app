import 'package:shared_preferences/shared_preferences.dart';

class PreferencesKeys {
  static const String accessToken = 'accessToken';
  static const String isUserFaceVerified = 'isUserFaceVerified';
  static const String recentSearch = 'recentSearch';
  static const String recentSearchPlaceId = 'recentSearchPlaceId';

  // Tutorial Guide Keys
  static const String chatOnboardingSeen = 'chatOnboardingSeen';
  static const String walletOnboardingSeen = 'walletOnboardingSeen';
  static const String eventsOnboardingScreen = 'eventsOnboardingScreen';
  static const String investmentsOnboardingScreen =
      'investmentsOnboardingScreen';
  static const String toursOnboardingScreen = 'toursOnboardingScreen';
  static const String documentsOnboardingSeen = 'documentsOnboardingSeen';
  static const String roommatesOnboardingSeen = 'roommatesOnboardingSeen';
  static const String offersOnboardingSeen = 'offersOnboardingSeen';
  static const String scheduleTourOnboardingSeen = 'scheduleTourOnboardingSeen';
  static const String reserveOnboardingSeen = 'reserveOnboardingSeen';
  static const String myStaysOnboardingSeen = 'myStaysOnboardingSeen';
  static const String getVerifiedOnboardingSeen = 'getVerifiedOnboardingSeen';
  static const String settingsOnboardingSeen = 'settingsOnboardingSeen';
  static const String maintenanceOnboardingSeen = 'maintenanceOnboardingSeen';
  static const String homeOnboardingSeen = 'homeOnboardingSeen';
  static const String wishlistOnboardingSeen = 'wishlistOnboardingSeen';

  // Shown on properties screen the first time it opens after a successful
  // tour scheduling, then cleared.
  static const String showSimilarListingsBanner = 'showSimilarListingsBanner';

  static const String walletAgreementAccepted = 'walletAgreementAccepted';
  static const String autoPayEnabled = 'autoPayEnabled';

  static const String preferredLanguage = 'preferredLanguage';

  // Last move-in date chosen in Schedule Tour, persisted so it prefills next time.
  static const String preferredMoveInDate = 'preferredMoveInDate';

  // Set once the tour credit report has been generated or skipped, so the
  // credit report screen isn't shown again on later tour scheduling.
  static const String tourCreditReportHandled = 'tourCreditReportHandled';

  /// Ids of tours for which the user has submitted a "Running late" update. The
  /// Running late button is hidden for these tours.
  static const String runningLateSubmittedTourIds =
      'runningLateSubmittedTourIds';
}

class PreferencesManager {
  static late SharedPreferences _preferences;

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<bool> setBool(String key, bool value) =>
      _preferences.setBool(key, value);

  static Future<bool> setString(String key, String value) =>
      _preferences.setString(key, value);

  static Future<bool> setInt(String key, int value) =>
      _preferences.setInt(key, value);

  static Future<bool> setDouble(String key, double value) =>
      _preferences.setDouble(key, value);

  static Future<bool> setStringList(String key, List<String> value) =>
      _preferences.setStringList(key, value);

  static bool getBool(String key) => _preferences.getBool(key) ?? false;

  static String? getString(String key) => _preferences.getString(key);

  static int getInt(String key) => _preferences.getInt(key) ?? 0;

  static double getDouble(String key) => _preferences.getDouble(key) ?? 0.0;

  static List<String> getStringList(String key) =>
      _preferences.getStringList(key) ?? [];

  static Future<bool> containsKey(String key) async =>
      _preferences.containsKey(key);

  /// Mark a tour as having a submitted "Running late" update (persisted).
  static Future<void> addRunningLateSubmittedTour(String tourId) async {
    final ids = getStringList(PreferencesKeys.runningLateSubmittedTourIds);
    if (!ids.contains(tourId)) {
      ids.add(tourId);
      await setStringList(PreferencesKeys.runningLateSubmittedTourIds, ids);
    }
  }

  /// Whether the user already submitted a "Running late" update for [tourId].
  static bool isRunningLateSubmitted(String tourId) =>
      getStringList(
        PreferencesKeys.runningLateSubmittedTourIds,
      ).contains(tourId);

  static Future<bool> remove(String key) => _preferences.remove(key);

  static Future<bool> clear() => _preferences.clear();

  static Future<bool> saveAccessToken(String token) =>
      _preferences.setString(PreferencesKeys.accessToken, token);

  static String? getAccessToken() =>
      _preferences.getString(PreferencesKeys.accessToken);

  static Future<bool> savePreferredLanguage(String code) =>
      _preferences.setString(PreferencesKeys.preferredLanguage, code);

  static String? getPreferredLanguage() =>
      _preferences.getString(PreferencesKeys.preferredLanguage);
}
