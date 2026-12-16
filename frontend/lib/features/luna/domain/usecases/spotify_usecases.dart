import 'package:dartz/dartz.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';
import 'package:lueur/features/luna/domain/repositories/spotify_repository.dart';

class SpotifyStatusUseCase {
  final SpotifyRepository _repo;
  SpotifyStatusUseCase(this._repo);
  bool get isConfigured => _repo.isConfigured;
  bool get isConnected => _repo.isConnected;
}

class ConnectSpotifyUseCase {
  final SpotifyRepository _repo;
  ConnectSpotifyUseCase(this._repo);
  Future<Either<Failure, Unit>> call() => _repo.connect();
}

class DisconnectSpotifyUseCase {
  final SpotifyRepository _repo;
  DisconnectSpotifyUseCase(this._repo);
  Future<void> call() => _repo.disconnect();
}

class GetSpotifyUserUseCase {
  final SpotifyRepository _repo;
  GetSpotifyUserUseCase(this._repo);
  Future<Either<Failure, SpotifyUser>> call() => _repo.me();
}

class GetMyPlaylistsUseCase {
  final SpotifyRepository _repo;
  GetMyPlaylistsUseCase(this._repo);
  Future<Either<Failure, List<SpotifyPlaylist>>> call() => _repo.myPlaylists();
}

/// Arma los "momentos" musicales de Luna (estudiar, dormir, ánimo) buscando
/// playlists en Spotify. Si recuerda que te gusta el lo-fi, lo dice.
class GetMusicMomentsUseCase {
  final SpotifyRepository _repo;
  GetMusicMomentsUseCase(this._repo);

  Future<List<MusicMoment>> call(List<MemoryEntity> memories) async {
    bool likes(String w) =>
        memories.any((m) => m.text.toLowerCase().contains(w));
    final lofi = likes('lo-fi') || likes('lofi');
    final base = [
      MusicMoment(
        key: 'focus',
        title: 'Para estudiar',
        illustration: 'focus',
        query: lofi ? 'lofi study' : 'música para estudiar concentración',
        why: lofi
            ? 'Sé que estudias mejor con lo-fi.'
            : 'Música tranquila para concentrarte.',
      ),
      const MusicMoment(
        key: 'sleep',
        title: 'Para dormir',
        illustration: 'moon',
        query: 'piano para dormir',
        why: 'Piano suave para que descanses.',
      ),
      const MusicMoment(
        key: 'energy',
        title: 'Para subir el ánimo',
        illustration: 'laugh',
        query: 'canciones buen ánimo',
        why: 'Para después de un día pesado.',
      ),
    ];
    final out = <MusicMoment>[];
    for (final m in base) {
      final r = await _repo.search(m.query);
      out.add(MusicMoment(
        key: m.key,
        title: m.title,
        illustration: m.illustration,
        query: m.query,
        why: m.why,
        playlists: r.getOrElse(() => const []),
      ));
    }
    return out;
  }
}

class PlayPlaylistUseCase {
  final SpotifyRepository _repo;
  PlayPlaylistUseCase(this._repo);
  Future<Either<Failure, Unit>> call(String uri) => _repo.play(uri);
}

enum PlaybackAction { pause, resume, next }

class ControlPlaybackUseCase {
  final SpotifyRepository _repo;
  ControlPlaybackUseCase(this._repo);
  Future<Either<Failure, Unit>> call(PlaybackAction a) => switch (a) {
        PlaybackAction.pause => _repo.pause(),
        PlaybackAction.resume => _repo.resume(),
        PlaybackAction.next => _repo.next(),
      };
}

class GetNowPlayingUseCase {
  final SpotifyRepository _repo;
  GetNowPlayingUseCase(this._repo);
  Future<Either<Failure, SpotifyNowPlaying?>> call() => _repo.nowPlaying();
}
