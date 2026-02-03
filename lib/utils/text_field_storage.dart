import 'package:shared_preferences/shared_preferences.dart';

class TextFieldStorage {
  static const String _cityKey = 'rental_preferences_city';
  static const String _localitiesKey = 'rental_preferences_localities';
  static const String _minPriceKey = 'rental_preferences_min_price';
  static const String _maxPriceKey = 'rental_preferences_max_price';

  // Save city text
  static Future<void> saveCityText(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, text);
  }

  // Get city text
  static Future<String> getCityText() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_cityKey) ?? '';
  }

  // Save localities text
  static Future<void> saveLocalitiesText(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localitiesKey, text);
  }

  // Get localities text
  static Future<String> getLocalitiesText() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localitiesKey) ?? '';
  }

  // Save min price
  static Future<void> saveMinPrice(String price) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_minPriceKey, price);
  }

  // Get min price
  static Future<String> getMinPrice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_minPriceKey) ?? '';
  }

  // Save max price
  static Future<void> saveMaxPrice(String price) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_maxPriceKey, price);
  }

  // Get max price
  static Future<String> getMaxPrice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_maxPriceKey) ?? '';
  }

  // Clear all text fields
  static Future<void> clearAllTexts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cityKey);
    await prefs.remove(_localitiesKey);
    await prefs.remove(_minPriceKey);
    await prefs.remove(_maxPriceKey);
  }
}
