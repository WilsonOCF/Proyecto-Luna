import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Configuración de Spotify. El Client ID sale del panel de desarrolladores
/// (developer.spotify.com/dashboard) y se pasa al compilar:
///   flutter run --dart-define=SPOTIFY_CLIENT_ID=xxxxxxxx
class SpotifyConfig {
  static const clientId = String.fromEnvironment('SPOTIFY_CLIENT_ID');
  static const callbackScheme = 'luna-diu';
  static const redirectUri = '$callbackScheme://spotify-callback';
  static const scopes = [
    'user-read-private',
    'playlist-read-private',
    'user-read-playback-state',
    'user-modify-playback-state',
    'user-read-currently-playing',
  ];

  static bool get isConfigured => clientId.isNotEmpty;
}

/// Error con mensaje legible para la persona.
class SpotifyException implements Exception {
  final String message;
  final bool needsActiveDevice;
  const SpotifyException(this.message, {this.needsActiveDevice = false});
  @override
  String toString() => message;
}

/// Login (OAuth Authorization Code + PKCE, sin secreto en la app) y llamadas
/// a la Web API de Spotify. Los tokens se guardan en el dispositivo.
class SpotifyDatasource {
  final SharedPreferences _prefs;
  final Dio _api = Dio(BaseOptions(baseUrl: 'https://api.spotify.com/v1'));
  final Dio _accounts =
      Dio(BaseOptions(baseUrl: 'https://accounts.spotify.com'));

  SpotifyDatasource(this._prefs);

  static const _kAccess = 'spotify_access_token';
  static const _kRefresh = 'spotify_refresh_token';
  static const _kExpires = 'spotify_expires_at';

  bool get isConnected => (_prefs.getString(_kRefresh) ?? '').isNotEmpty;

  // ── Login ──────────────────────────────────────────────────────────────
  String _randomVerifier() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final r = Random.secure();
    return List.generate(64, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<void> connect() async {
    if (!SpotifyConfig.isConfigured) {
      throw const SpotifyException(
          'Falta configurar el Client ID de Spotify en la app.');
    }
    final verifier = _randomVerifier();
    final challenge = base64Url
        .encode(sha256.convert(utf8.encode(verifier)).bytes)
        .replaceAll('=', '');
    final url = Uri.https('accounts.spotify.com', '/authorize', {
      'client_id': SpotifyConfig.clientId,
      'response_type': 'code',
      'redirect_uri': SpotifyConfig.redirectUri,
      'code_challenge_method': 'S256',
      'code_challenge': challenge,
      'scope': SpotifyConfig.scopes.join(' '),
    });
    final result = await FlutterWebAuth2.authenticate(
      url: url.toString(),
      callbackUrlScheme: SpotifyConfig.callbackScheme,
    );
    final params = Uri.parse(result).queryParameters;
    final code = params['code'];
    if (code == null) {
      throw SpotifyException(params['error'] == 'access_denied'
          ? 'Cancelaste la conexión con Spotify.'
          : 'Spotify no devolvió permiso (${params['error'] ?? 'sin código'}).');
    }
    final token = await _accounts.post(
      '/api/token',
      data: {
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': SpotifyConfig.redirectUri,
        'client_id': SpotifyConfig.clientId,
        'code_verifier': verifier,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    await _saveTokens(token.data as Map<String, dynamic>);
  }

  Future<void> disconnect() async {
    await _prefs.remove(_kAccess);
    await _prefs.remove(_kRefresh);
    await _prefs.remove(_kExpires);
  }

  Future<void> _saveTokens(Map<String, dynamic> t) async {
    await _prefs.setString(_kAccess, t['access_token'] as String);
    if (t['refresh_token'] != null)
      await _prefs.setString(_kRefresh, t['refresh_token'] as String);
    final expires = DateTime.now()
        .add(Duration(seconds: (t['expires_in'] as int? ?? 3600) - 60));
    await _prefs.setInt(_kExpires, expires.millisecondsSinceEpoch);
  }

  Future<String> _token() async {
    final expires = _prefs.getInt(_kExpires) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch < expires)
      return _prefs.getString(_kAccess)!;
    final refresh = _prefs.getString(_kRefresh);
    if (refresh == null)
      throw const SpotifyException('Conecta tu Spotify para continuar.');
    final r = await _accounts.post(
      '/api/token',
      data: {
        'grant_type': 'refresh_token',
        'refresh_token': refresh,
        'client_id': SpotifyConfig.clientId
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    await _saveTokens(r.data as Map<String, dynamic>);
    return _prefs.getString(_kAccess)!;
  }

  Future<Response<dynamic>> _call(String method, String path,
      {Map<String, dynamic>? query, Object? body}) async {
    try {
      return await _api.request(
        path,
        queryParameters: query,
        data: body,
        options: Options(
            method: method,
            headers: {'Authorization': 'Bearer ${await _token()}'}),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final reason = data is Map
          ? (data['error'] is Map
              ? data['error']['reason'] ?? data['error']['message']
              : null)
          : null;
      if (status == 404 &&
          (reason == 'NO_ACTIVE_DEVICE' || path.startsWith('/me/player'))) {
        throw const SpotifyException(
            'Abre la app de Spotify en tu teléfono para reproducir.',
            needsActiveDevice: true);
      }
      if (status == 403 && path.startsWith('/me/player')) {
        throw const SpotifyException(
            'Para controlar la música desde Luna, Spotify pide una cuenta Premium.');
      }
      if (status == 403) {
        throw const SpotifyException(
            'Tu cuenta aún no está autorizada en la app de Spotify (modo desarrollo: añádela en el panel de Spotify).');
      }
      if (status == 401) {
        await disconnect();
        throw const SpotifyException(
            'Tu sesión de Spotify expiró. Vuelve a conectarla.');
      }
      throw SpotifyException(
          'Spotify no respondió (${status ?? 'sin conexión'}).');
    }
  }

  // ── Web API ────────────────────────────────────────────────────────────
  Future<SpotifyUser> me() async {
    final d = (await _call('GET', '/me')).data as Map<String, dynamic>;
    return SpotifyUser(
        name: (d['display_name'] ?? d['id'] ?? '') as String,
        isPremium: d['product'] == 'premium');
  }

  SpotifyPlaylist _playlist(Map<String, dynamic> p) {
    final images = (p['images'] as List<dynamic>?) ?? const [];
    return SpotifyPlaylist(
      id: p['id'] as String,
      uri: p['uri'] as String,
      name: (p['name'] ?? '') as String,
      owner: ((p['owner'] as Map<String, dynamic>?)?['display_name'] ?? '')
          as String,
      imageUrl: images.isNotEmpty
          ? (images.first as Map<String, dynamic>)['url'] as String?
          : null,
      tracks: ((p['tracks'] as Map<String, dynamic>?)?['total'] ?? 0) as int,
      webUrl: ((p['external_urls'] as Map<String, dynamic>?)?['spotify'] ?? '')
          as String,
    );
  }

  Future<List<SpotifyPlaylist>> myPlaylists() async {
    final d = (await _call('GET', '/me/playlists', query: {'limit': 10})).data
        as Map<String, dynamic>;
    return ((d['items'] as List<dynamic>?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_playlist)
        .toList();
  }

  Future<List<SpotifyPlaylist>> searchPlaylists(String query,
      {int limit = 3}) async {
    final d = (await _call('GET', '/search',
            query: {'q': query, 'type': 'playlist', 'limit': limit}))
        .data as Map<String, dynamic>;
    final items = ((d['playlists'] as Map<String, dynamic>?)?['items']
            as List<dynamic>?) ??
        const [];
    // Spotify a veces devuelve null dentro de la lista.
    return items.whereType<Map<String, dynamic>>().map(_playlist).toList();
  }

  Future<void> play(String contextUri) =>
      _call('PUT', '/me/player/play', body: {'context_uri': contextUri});
  Future<void> resume() => _call('PUT', '/me/player/play');
  Future<void> pause() => _call('PUT', '/me/player/pause');
  Future<void> next() => _call('POST', '/me/player/next');

  Future<SpotifyNowPlaying?> nowPlaying() async {
    final r = await _call('GET', '/me/player/currently-playing');
    if (r.statusCode == 204 || r.data == null || r.data is! Map) return null;
    final d = r.data as Map<String, dynamic>;
    final item = d['item'] as Map<String, dynamic>?;
    if (item == null) return null;
    final artists = ((item['artists'] as List<dynamic>?) ?? const [])
        .map((a) => (a as Map<String, dynamic>)['name'])
        .join(', ');
    final images = ((item['album'] as Map<String, dynamic>?)?['images']
            as List<dynamic>?) ??
        const [];
    return SpotifyNowPlaying(
      title: (item['name'] ?? '') as String,
      artist: artists,
      imageUrl: images.isNotEmpty
          ? (images.last as Map<String, dynamic>)['url'] as String?
          : null,
      isPlaying: d['is_playing'] == true,
    );
  }
}
