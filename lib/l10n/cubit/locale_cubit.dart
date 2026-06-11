import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/app_locales.dart';

/// Holds the app's active [Locale] and drives runtime language switching.
///
/// `MaterialApp.locale` listens to this cubit; emitting a new locale rebuilds
/// the widget tree in the selected language. The choice is persisted via
/// [PreferencesManager] so it survives restarts.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(_initialLocale());

  static Locale _initialLocale() {
    final savedCode = PreferencesManager.getPreferredLanguage();
    return AppLocales.localeFromCode(savedCode) ?? AppLocales.fallbackLocale;
  }

  /// Switches the active language and persists the choice.
  Future<void> setLocale(Locale locale) async {
    await PreferencesManager.savePreferredLanguage(
      AppLocales.codeFromLocale(locale),
    );
    if (locale != state) emit(locale);
  }
}
