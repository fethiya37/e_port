import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppLocale {
  AppLocale._();

  static const String _storageKey = 'app_language';

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const Locale defaultLocale = Locale('am');

  static const List<Locale> supportedLocales = [Locale('en'), Locale('am')];

  static final ValueNotifier<Locale> notifier = ValueNotifier<Locale>(
    defaultLocale,
  );

  static Locale get locale => notifier.value;

  static String get languageCode => locale.languageCode;

  static bool get isAmharic => languageCode == 'am';

  static bool get isEnglish => languageCode == 'en';

  static Future<void> initialize() async {
    try {
      final savedLanguage = await _storage.read(key: _storageKey);

      if (savedLanguage == 'en' || savedLanguage == 'am') {
        notifier.value = Locale(savedLanguage!);
      }
    } catch (_) {
      notifier.value = defaultLocale;
    }
  }

  static Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'am') {
      return;
    }

    notifier.value = Locale(languageCode);

    try {
      await _storage.write(key: _storageKey, value: languageCode);
    } catch (_) {}
  }

  static Future<void> changeLanguage(String languageCode) {
    return setLanguage(languageCode);
  }

  static Future<void> toggleLanguage() {
    return setLanguage(isAmharic ? 'en' : 'am');
  }

  static String translate({required String en, required String am}) {
    return isAmharic ? am : en;
  }
}
