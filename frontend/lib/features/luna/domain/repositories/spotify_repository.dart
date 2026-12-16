import 'package:dartz/dartz.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';

/// No hay ningún dispositivo de Spotify activo para reproducir.
class SpotifyNoDeviceFailure extends Failure {
  const SpotifyNoDeviceFailure(super.message);
}

abstract class SpotifyRepository {
  bool get isConfigured;
  bool get isConnected;
  Future<Either<Failure, Unit>> connect();
  Future<void> disconnect();
  Future<Either<Failure, SpotifyUser>> me();
  Future<Either<Failure, List<SpotifyPlaylist>>> myPlaylists();
  Future<Either<Failure, List<SpotifyPlaylist>>> search(String query,
      {int limit = 3});
  Future<Either<Failure, Unit>> play(String uri);
  Future<Either<Failure, Unit>> pause();
  Future<Either<Failure, Unit>> resume();
  Future<Either<Failure, Unit>> next();
  Future<Either<Failure, SpotifyNowPlaying?>> nowPlaying();
}
