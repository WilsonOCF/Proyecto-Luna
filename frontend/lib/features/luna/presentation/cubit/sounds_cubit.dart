import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/audio/ambient_sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundsState extends Equatable {
  final Map<String, double> volumes; // 0..1
  final bool playing;
  final int timerMinutes; // 0 = sin límite
  final Duration? remaining;

  const SoundsState(
      {required this.volumes,
      this.playing = false,
      this.timerMinutes = 30,
      this.remaining});

  SoundsState copyWith(
          {Map<String, double>? volumes,
          bool? playing,
          int? timerMinutes,
          Duration? remaining,
          bool clearRemaining = false}) =>
      SoundsState(
        volumes: volumes ?? this.volumes,
        playing: playing ?? this.playing,
        timerMinutes: timerMinutes ?? this.timerMinutes,
        remaining: clearRemaining ? null : (remaining ?? this.remaining),
      );

  @override
  List<Object?> get props => [volumes, playing, timerMinutes, remaining];
}

/// Mezclador: volumen por sonido, play/pausa y temporizador para dormir.
/// La mezcla se recuerda en el teléfono. (Depende del servicio de audio del
/// dispositivo, no hay lógica de negocio que pasar por casos de uso.)
class SoundsCubit extends Cubit<SoundsState> {
  final AmbientSoundService _audio;
  final SharedPreferences _prefs;
  Timer? _timer;

  static const _kMix = 'luna_sound_mix';
  static const defaultMix = {
    'lluvia': 0.7,
    'olas': 0.0,
    'fogata': 0.3,
    'bosque': 0.0,
    'viento': 0.0
  };

  SoundsCubit(this._audio, this._prefs)
      : super(SoundsState(volumes: _load(_prefs)));

  static Map<String, double> _load(SharedPreferences p) {
    final saved = p.getStringList(_kMix);
    if (saved == null || saved.length != AmbientSoundService.sounds.length)
      return Map.of(defaultMix);
    return {
      for (var i = 0; i < saved.length; i++)
        AmbientSoundService.sounds[i]: double.tryParse(saved[i]) ?? 0,
    };
  }

  void _save() => _prefs.setStringList(
        _kMix,
        AmbientSoundService.sounds
            .map((id) => (state.volumes[id] ?? 0).toStringAsFixed(2))
            .toList(),
      );

  Future<void> setVolume(String id, double v) async {
    emit(state.copyWith(volumes: {...state.volumes, id: v}));
    _save();
    await _audio.setVolume(id, v);
  }

  void setTimer(int minutes) {
    emit(state.copyWith(timerMinutes: minutes));
    if (state.playing) _startTimer();
  }

  Future<void> toggle() async {
    if (state.playing) {
      await stop();
      return;
    }
    await _audio.play(state.volumes);
    emit(state.copyWith(playing: true));
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (state.timerMinutes == 0) {
      emit(state.copyWith(clearRemaining: true));
      return;
    }
    var left = Duration(minutes: state.timerMinutes);
    emit(state.copyWith(remaining: left));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      left -= const Duration(seconds: 1);
      if (left <= Duration.zero) {
        stop();
      } else if (!isClosed) {
        emit(state.copyWith(remaining: left));
      }
    });
  }

  Future<void> stop() async {
    _timer?.cancel();
    await _audio.stop();
    if (!isClosed) emit(state.copyWith(playing: false, clearRemaining: true));
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _audio.stop();
    return super.close();
  }
}
