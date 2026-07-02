import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'language';

  static const List<Locale> supportedLocales = [
    Locale('fr'),
    Locale('en'),
    Locale('ar'),
  ];

  static const Map<String, String> languageNames = {
    'fr': 'Fran\u00e7ais',
    'en': 'English',
    'ar': '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
  };

  static const Locale defaultLocale = Locale('fr');

  static Locale get currentLocale {
    return normalize(WidgetsBinding.instance.platformDispatcher.locale);
  }

  static Future<Locale> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return localeFromLanguageCode(prefs.getString(_languageKey));
  }

  static Future<void> saveLocale(Locale locale) {
    return saveLanguage(locale.languageCode);
  }

  static Future<void> saveLanguage(String languageCode) async {
    final locale = localeFromLanguageCode(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
  }

  static Locale normalize(Locale locale) {
    return localeFromLanguageCode(locale.languageCode);
  }

  static Locale localeFromLanguageCode(String? languageCode) {
    return supportedLocales.firstWhere(
      (locale) => locale.languageCode == languageCode,
      orElse: () => defaultLocale,
    );
  }

  static Locale resolveLocale(
    Locale? locale,
    Iterable<Locale> supportedLocales,
  ) {
    if (locale == null) return defaultLocale;

    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return supportedLocale;
      }
    }

    return defaultLocale;
  }

  static String languageName(Locale locale) {
    return languageNames[normalize(locale).languageCode] ??
        languageNames[defaultLocale.languageCode]!;
  }

  static String translate(String key) {
    return key;
  }
}
