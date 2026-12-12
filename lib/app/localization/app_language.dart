import 'package:flutter/widgets.dart';

enum AppLanguage {
  english('en', 'US', 'language_english'),
  arabic('ar', 'SA', 'language_arabic');

  const AppLanguage(this.languageCode, this.countryCode, this.labelKey);

  final String languageCode;
  final String countryCode;
  final String labelKey;

  Locale get locale => Locale(languageCode, countryCode);

  bool get isRtl => this == AppLanguage.arabic;

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
        (language) => language.languageCode == code,
        orElse: () => AppLanguage.english,
      );

  static List<Locale> get supportedLocales =>
      AppLanguage.values.map((language) => language.locale).toList(growable: false);
}
