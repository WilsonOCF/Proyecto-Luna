enum AppLanguage {
  es,
  en;

  String get code => name;

  static AppLanguage fromCode(String? code) {
    return switch (code) {
      'en' => AppLanguage.en,
      _ => AppLanguage.es,
    };
  }
}
