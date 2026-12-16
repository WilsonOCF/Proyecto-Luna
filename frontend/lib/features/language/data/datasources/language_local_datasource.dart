import 'package:shared_preferences/shared_preferences.dart';

/// [SharedPreferences] is pre-fetched in `main()`, so reads here are synchronous.
class LanguageLocalDatasource {
  static const String preferenceKey = 'preferred_language';
  static const List<String> _validCodes = ['es', 'en'];

  final SharedPreferences _prefs;

  LanguageLocalDatasource(this._prefs);

  /// Returns `null` if missing or unsupported — absence is never an error.
  String? getLanguageCode() {
    final stored = _prefs.getString(preferenceKey);
    if (stored == null || !_validCodes.contains(stored)) return null;
    return stored;
  }

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(preferenceKey, code);
  }
}
