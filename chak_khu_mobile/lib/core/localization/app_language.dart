import 'dart:ui';

enum AppLanguage {
  khmer('km'),
  english('en');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);

  AppLanguage get other => switch (this) {
    AppLanguage.khmer => AppLanguage.english,
    AppLanguage.english => AppLanguage.khmer,
  };

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// Khmer comes first: English is used only when the phone itself is in
  /// English, because its screen reader voice is then likely to be English too.
  static AppLanguage forDevice(Locale locale) =>
      fromCode(locale.languageCode) ?? AppLanguage.khmer;
}
