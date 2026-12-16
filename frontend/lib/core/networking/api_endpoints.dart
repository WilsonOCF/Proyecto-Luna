class ApiEndpoints {
  // Backend local por defecto (10.0.2.2 = tu PC visto desde el emulador Android).
  // Para usar otro: --dart-define=API_BASE_URL=https://...
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
  static const String _v1 = '/api/v1';

  static const String authVerify = '$_v1/auth/verify/';

  static const String accountsMe = '$_v1/accounts/me/';
  static const String deleteAccount = '$_v1/accounts/delete-account/';

  static const String generate = '$_v1/companion/generate/';
  static const String history = '$_v1/companion/history/';
  static const String weeklyLetter = '$_v1/companion/weekly-letter/';
  static const String activity = '$_v1/companion/activity/';
  static const String report = '$_v1/companion/report/';
  static const String deleteAllEntries = '$_v1/companion/entries/delete-all/';

  static String deleteEntry(String entryId) =>
      '$_v1/companion/entries/$entryId/delete/';
}
