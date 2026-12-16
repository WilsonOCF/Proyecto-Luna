import 'package:equatable/equatable.dart';

class SpotifyUser extends Equatable {
  final String name;
  final bool isPremium;
  const SpotifyUser({required this.name, required this.isPremium});
  @override
  List<Object?> get props => [name, isPremium];
}

class SpotifyPlaylist extends Equatable {
  final String id;
  final String uri;
  final String name;
  final String owner;
  final String? imageUrl;
  final int tracks;
  final String webUrl;

  const SpotifyPlaylist({
    required this.id,
    required this.uri,
    required this.name,
    this.owner = '',
    this.imageUrl,
    this.tracks = 0,
    this.webUrl = '',
  });

  @override
  List<Object?> get props => [id, uri, name, owner, imageUrl, tracks, webUrl];
}

class SpotifyNowPlaying extends Equatable {
  final String title;
  final String artist;
  final String? imageUrl;
  final bool isPlaying;

  const SpotifyNowPlaying(
      {required this.title,
      required this.artist,
      this.imageUrl,
      this.isPlaying = false});

  @override
  List<Object?> get props => [title, artist, imageUrl, isPlaying];
}

/// Una sugerencia musical de Luna para un momento concreto.
class MusicMoment extends Equatable {
  final String key; // focus | sleep | energy
  final String title;
  final String illustration;
  final String query; // búsqueda en Spotify
  final String why;
  final List<SpotifyPlaylist> playlists;

  const MusicMoment({
    required this.key,
    required this.title,
    required this.illustration,
    required this.query,
    required this.why,
    this.playlists = const [],
  });

  @override
  List<Object?> get props => [key, title, illustration, query, why, playlists];
}
