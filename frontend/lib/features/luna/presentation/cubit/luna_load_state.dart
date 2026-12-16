import 'package:equatable/equatable.dart';
import 'package:lueur/core/errors/failures.dart';

/// Estado genérico de carga para las pantallas de Luna.
sealed class LunaLoad<T> extends Equatable {
  const LunaLoad();

  @override
  List<Object?> get props => [];
}

final class LunaLoading<T> extends LunaLoad<T> {
  const LunaLoading();
}

final class LunaLoaded<T> extends LunaLoad<T> {
  final T data;
  const LunaLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class LunaFailed<T> extends LunaLoad<T> {
  final String message;
  final bool offline;
  const LunaFailed(this.message, {this.offline = false});

  factory LunaFailed.from(Failure f) => LunaFailed(
        f is NetworkOfflineFailure
            ? 'Sin conexión. Revisa tu internet e inténtalo de nuevo.'
            : f.message,
        offline: f is NetworkOfflineFailure,
      );

  @override
  List<Object?> get props => [message, offline];
}
