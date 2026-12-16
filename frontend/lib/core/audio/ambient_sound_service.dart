import 'package:audioplayers/audioplayers.dart';

/// Sonidos ambientales propios (assets/sounds/*.wav, bucles sin cortes).
/// Cada sonido tiene su propio reproductor para poder mezclarlos.
class AmbientSoundService {
  static const sounds = ['lluvia', 'olas', 'fogata', 'bosque', 'viento'];

  final Map<String, AudioPlayer> _players = {};
  bool _playing = false;

  bool get isPlaying => _playing;

  /// Crea el reproductor y ESPERA a configurarlo antes de usarlo: cambiar el
  /// contexto de audio después de dar play reinicia el reproductor (silencio).
  Future<AudioPlayer> _player(String id) async {
    final existing = _players[id];
    if (existing != null) return existing;
    final p = AudioPlayer(playerId: 'ambient_$id');
    await p.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          usageType: AndroidUsageType.media,
          contentType: AndroidContentType.music,
          audioFocus: AndroidAudioFocus.none, // que los 5 sonidos se mezclen
        ),
      ),
    );
    await p.setReleaseMode(ReleaseMode.loop);
    _players[id] = p;
    return p;
  }

  Future<void> _start(AudioPlayer p, String id, double v) async {
    await p.setVolume(v);
    if (p.state != PlayerState.playing) {
      await p.play(AssetSource('sounds/$id.wav'), volume: v);
    }
  }

  /// [volumes]: 0..1 por sonido. Los que están en 0 no se reproducen.
  Future<void> play(Map<String, double> volumes) async {
    _playing = true;
    for (final id in sounds) {
      final v = volumes[id] ?? 0;
      final p = await _player(id);
      if (v <= 0) {
        await p.stop();
        continue;
      }
      await _start(p, id, v);
    }
  }

  Future<void> setVolume(String id, double v) async {
    if (!_playing) return;
    final p = await _player(id);
    if (v <= 0) {
      await p.stop();
    } else {
      await _start(p, id, v);
    }
  }

  Future<void> stop() async {
    _playing = false;
    for (final p in _players.values) {
      await p.stop();
    }
  }
}
