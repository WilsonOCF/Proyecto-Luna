import 'package:shared_preferences/shared_preferences.dart';

/// Sesión de invitado del backend ("Authorization: Guest <token>").
///
/// El token se guarda en el teléfono para que, al volver a entrar como
/// invitado, se recupere lo que se hizo. Solo se usa mientras [active]
/// (modo invitado); con una cuenta real manda el token de Firebase.
class GuestSession {
  GuestSession._();

  static const _kToken = 'luna_guest_token';
  static SharedPreferences? _prefs;
  static String? _token;
  static bool _active = false;

  static void init(SharedPreferences prefs) {
    _prefs = prefs;
    _token = prefs.getString(_kToken);
  }

  static String? get token => _token;
  static bool get active => _active && (_token?.isNotEmpty ?? false);

  static Future<void> start(String token) async {
    _token = token;
    _active = true;
    await _prefs?.setString(_kToken, token);
  }

  /// Sale del modo invitado (el token queda guardado para la próxima vez).
  static void end() => _active = false;
}
