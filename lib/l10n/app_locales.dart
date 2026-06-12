import 'package:flutter/material.dart';
import 'package:revun/utils/image_path.dart';

/// Single source of truth for the languages the app supports.
///
/// Used by:
///  - the language picker (`choose_language_view.dart`), and
///  - `MaterialApp.supportedLocales` (via [AppLocales.supportedLocales]).
///
/// Each [AppLanguage] carries either a PNG [assetIcon] (existing flags) or an
/// [emojiFlag] fallback for languages that don't have an icon asset yet.
class AppLanguage {
  const AppLanguage({
    required this.name,
    required this.code,
    required this.locale,
    this.assetIcon,
    this.emojiFlag,
  });

  /// Display name shown in the picker.
  final String name;

  /// Stable code persisted in preferences (e.g. `en`, `zh`, `zh_Hant`).
  final String code;

  /// Flutter [Locale] used by `MaterialApp.locale` / gen-l10n.
  final Locale locale;

  /// PNG asset path, when a flag icon exists in `assets/language/`.
  final String? assetIcon;

  /// Unicode flag emoji fallback when no asset icon exists yet.
  final String? emojiFlag;
}

class AppLocales {
  AppLocales._();

  /// Top languages spoken in Canada. Existing entries (English, French,
  /// Mandarin, Spanish, German, Japanese) keep their PNG icons; the newly
  /// added ones use an emoji-flag fallback until real icons are provided.
  static const List<AppLanguage> all = [
    AppLanguage(
      name: 'English',
      code: 'en',
      locale: Locale('en'),
      assetIcon: ImagePath.englishLanguageIcon,
    ),
    AppLanguage(
      name: 'French',
      code: 'fr',
      locale: Locale('fr'),
      assetIcon: ImagePath.frenchLanguageIcon,
    ),
    AppLanguage(
      name: 'Mandarin',
      code: 'zh',
      locale: Locale('zh'),
      assetIcon: ImagePath.chineseLanguageIcon,
    ),
    AppLanguage(
      name: 'Punjabi',
      code: 'pa',
      locale: Locale('pa'),
      emojiFlag: '🇮🇳',
    ),
    AppLanguage(
      name: 'Cantonese',
      code: 'zh_Hant',
      locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      emojiFlag: '🇭🇰',
    ),
    AppLanguage(
      name: 'Spanish',
      code: 'es',
      locale: Locale('es'),
      assetIcon: ImagePath.spanishLanguageIcon,
    ),
    AppLanguage(
      name: 'Arabic',
      code: 'ar',
      locale: Locale('ar'),
      emojiFlag: '🇸🇦',
    ),
    AppLanguage(
      name: 'Tagalog',
      code: 'fil',
      locale: Locale('fil'),
      emojiFlag: '🇵🇭',
    ),
    AppLanguage(
      name: 'Italian',
      code: 'it',
      locale: Locale('it'),
      emojiFlag: '🇮🇹',
    ),
    AppLanguage(
      name: 'German',
      code: 'de',
      locale: Locale('de'),
      assetIcon: ImagePath.germanLanguageIcon,
    ),
    AppLanguage(
      name: 'Japanese',
      code: 'ja',
      locale: Locale('ja'),
      assetIcon: ImagePath.japaneseLanguageIcon,
    ),
  ];

  /// Locales fed to `MaterialApp.supportedLocales`.
  static List<Locale> get supportedLocales =>
      all.map((e) => e.locale).toList();

  /// Default locale when no preference is stored.
  static const Locale fallbackLocale = Locale('en');

  /// Resolves a stored preference [code] to its [AppLanguage]. Defaults to
  /// English (the first entry) when the code is null or unknown, so callers
  /// always get a renderable name + flag.
  static AppLanguage languageFromCode(String? code) {
    for (final lang in all) {
      if (lang.code == code) return lang;
    }
    return all.first;
  }

  /// Resolves a stored preference [code] to its [Locale]. Null when unknown.
  static Locale? localeFromCode(String? code) {
    if (code == null) return null;
    for (final lang in all) {
      if (lang.code == code) return lang.locale;
    }
    return null;
  }

  /// Resolves a [locale] back to its persisted code, defaulting to `en`.
  static String codeFromLocale(Locale locale) {
    for (final lang in all) {
      if (lang.locale == locale) return lang.code;
    }
    return 'en';
  }
}
