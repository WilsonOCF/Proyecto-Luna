import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/data/datasources/spotify_datasource.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';
import 'package:lueur/features/luna/domain/repositories/spotify_repository.dart';

class SpotifyRepositoryImpl implements SpotifyRepository {
  final SpotifyDatasource _ds;
  SpotifyRepositoryImpl(this._ds);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on SpotifyException catch (e) {
      return Left(e.needsActiveDevice
          ? SpotifyNoDeviceFailure(e.message)
          : ServerFailure(e.message));
    } on PlatformException catch (e) {
      // El usuario cerró la ventana de login.
      return e.code == 'CANCELED'
          ? const Left(CancellationFailure())
          : Left(ServerFailure(e.message ?? 'Error de Spotify'));
    } catch (e) {
      return Left(NetworkFailure('No se pudo conectar con Spotify: $e'));
    }
  }

  @override
  bool get isConfigured => SpotifyConfig.isConfigured;
  @override
  bool get isConnected => _ds.isConnected;
  @override
  Future<Either<Failure, Unit>> connect() => _guard(() async {
        await _ds.connect();
        return unit;
      });
  @override
  Future<void> disconnect() => _ds.disconnect();
  @override
  Future<Either<Failure, SpotifyUser>> me() => _guard(_ds.me);
  @override
  Future<Either<Failure, List<SpotifyPlaylist>>> myPlaylists() =>
      _guard(_ds.myPlaylists);
  @override
  Future<Either<Failure, List<SpotifyPlaylist>>> search(String q,
          {int limit = 3}) =>
      _guard(() => _ds.searchPlaylists(q, limit: limit));
  @override
  Future<Either<Failure, Unit>> play(String uri) => _guard(() async {
        await _ds.play(uri);
        return unit;
      });
  @override
  Future<Either<Failure, Unit>> pause() => _guard(() async {
        await _ds.pause();
        return unit;
      });
  @override
  Future<Either<Failure, Unit>> resume() => _guard(() async {
        await _ds.resume();
        return unit;
      });
  @override
  Future<Either<Failure, Unit>> next() => _guard(() async {
        await _ds.next();
        return unit;
      });
  @override
  Future<Either<Failure, SpotifyNowPlaying?>> nowPlaying() =>
      _guard(_ds.nowPlaying);
}
