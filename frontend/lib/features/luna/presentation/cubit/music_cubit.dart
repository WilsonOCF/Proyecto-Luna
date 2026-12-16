import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';
import 'package:lueur/features/luna/domain/repositories/spotify_repository.dart';
import 'package:lueur/features/luna/domain/usecases/luna_usecases.dart';
import 'package:lueur/features/luna/domain/usecases/spotify_usecases.dart';

sealed class MusicState extends Equatable {
  const MusicState();
  @override
  List<Object?> get props => [];
}

/// La app no tiene Client ID de Spotify (falta crear la app en el panel).
final class MusicNotConfigured extends MusicState {
  const MusicNotConfigured();
}

final class MusicDisconnected extends MusicState {
  final String? message;
  const MusicDisconnected({this.message});
  @override
  List<Object?> get props => [message];
}

final class MusicLoading extends MusicState {
  const MusicLoading();
}

final class MusicReady extends MusicState {
  final SpotifyUser user;
  final List<MusicMoment> moments;
  final List<SpotifyPlaylist> myPlaylists;
  final SpotifyNowPlaying? nowPlaying;
  final String? message; // aviso puntual (p. ej. "abre Spotify")
  final SpotifyPlaylist?
      needsDeviceFor; // playlist que no se pudo reproducir aquí

  const MusicReady({
    required this.user,
    required this.moments,
    required this.myPlaylists,
    this.nowPlaying,
    this.message,
    this.needsDeviceFor,
  });

  MusicReady copyWith({
    SpotifyNowPlaying? nowPlaying,
    bool clearNowPlaying = false,
    String? message,
    SpotifyPlaylist? needsDeviceFor,
  }) =>
      MusicReady(
        user: user,
        moments: moments,
        myPlaylists: myPlaylists,
        nowPlaying: clearNowPlaying ? null : (nowPlaying ?? this.nowPlaying),
        message: message,
        needsDeviceFor: needsDeviceFor,
      );

  @override
  List<Object?> get props =>
      [user, moments, myPlaylists, nowPlaying, message, needsDeviceFor];
}

class MusicCubit extends Cubit<MusicState> {
  final SpotifyStatusUseCase _status;
  final ConnectSpotifyUseCase _connect;
  final DisconnectSpotifyUseCase _disconnect;
  final GetSpotifyUserUseCase _me;
  final GetMyPlaylistsUseCase _myPlaylists;
  final GetMusicMomentsUseCase _moments;
  final PlayPlaylistUseCase _play;
  final ControlPlaybackUseCase _control;
  final GetNowPlayingUseCase _nowPlaying;
  final GetMemoriesUseCase _memories;
  Timer? _poll;

  MusicCubit(
    this._status,
    this._connect,
    this._disconnect,
    this._me,
    this._myPlaylists,
    this._moments,
    this._play,
    this._control,
    this._nowPlaying,
    this._memories,
  ) : super(const MusicLoading());

  Future<void> load() async {
    if (!_status.isConfigured) return emit(const MusicNotConfigured());
    if (!_status.isConnected) return emit(const MusicDisconnected());
    emit(const MusicLoading());
    final me = await _me();
    if (isClosed) return;
    await me.fold(
      (f) async => emit(MusicDisconnected(message: f.message)),
      (user) async {
        final memories = (await _memories()).getOrElse(() => const []);
        final moments = await _moments(memories);
        final mine = (await _myPlaylists()).getOrElse(() => const []);
        final now = (await _nowPlaying()).getOrElse(() => null);
        if (isClosed) return;
        emit(MusicReady(
            user: user, moments: moments, myPlaylists: mine, nowPlaying: now));
        _startPolling();
      },
    );
  }

  Future<void> connect() async {
    final r = await _connect();
    if (isClosed) return;
    await r.fold(
      (f) async => emit(MusicDisconnected(
          message: f is CancellationFailure ? null : f.message)),
      (_) => load(),
    );
  }

  Future<void> disconnect() async {
    _poll?.cancel();
    await _disconnect();
    emit(const MusicDisconnected());
  }

  Future<void> play(SpotifyPlaylist p) async {
    final r = await _play(p.uri);
    _afterControl(r, playlist: p);
  }

  Future<void> control(PlaybackAction a) async =>
      _afterControl(await _control(a));

  void _afterControl(Either<Failure, Unit> r, {SpotifyPlaylist? playlist}) {
    final s = state;
    if (s is! MusicReady || isClosed) return;
    r.fold(
      (f) => emit(s.copyWith(
        message: f.message,
        needsDeviceFor: f is SpotifyNoDeviceFailure ? playlist : null,
      )),
      (_) {
        emit(s.copyWith());
        Future.delayed(const Duration(milliseconds: 800), refreshNowPlaying);
      },
    );
  }

  Future<void> refreshNowPlaying() async {
    final s = state;
    if (s is! MusicReady || isClosed) return;
    final now = await _nowPlaying();
    if (isClosed) return;
    now.fold((_) {},
        (n) => emit(s.copyWith(nowPlaying: n, clearNowPlaying: n == null)));
  }

  void _startPolling() {
    _poll?.cancel();
    _poll =
        Timer.periodic(const Duration(seconds: 10), (_) => refreshNowPlaying());
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
