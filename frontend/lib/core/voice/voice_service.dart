import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Voz de Luna: dictado (voz → texto) y lectura en voz alta (texto → voz).
/// Usa el reconocimiento y la voz del propio teléfono: sin API de pago.
class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  /// Modo voz: Luna lee en voz alta cada respuesta nueva.
  final ValueNotifier<bool> autoSpeak = ValueNotifier(false);
  String? _localeId;

  bool _ttsReady = false;

  /// Dictado: solo se inicializa (y pide el micrófono) cuando se usa el micrófono.
  Future<bool> _initStt() async {
    if (_ready) return true;
    _ready = await _stt.initialize();
    if (_ready) {
      final locales = await _stt.locales();
      final id = locales.map((l) => l.localeId).firstWhere(
          (id) => id.toLowerCase().startsWith('es'),
          orElse: () => '');
      _localeId = id.isEmpty ? null : id;
    }
    return _ready;
  }

  /// Voz de Luna: no necesita permisos.
  Future<void> _initTts() async {
    if (_ttsReady) return;
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.1);
    _ttsReady = true;
  }

  bool get isListening => _stt.isListening;

  /// Empieza a escuchar. [onText] recibe el texto parcial y si ya es final.
  /// Devuelve false si el teléfono no tiene reconocimiento de voz o no dio permiso.
  Future<bool> listen(void Function(String text, bool isFinal) onText) async {
    if (!await _initStt()) return false;
    await _stt.listen(
      localeId: _localeId,
      onResult: (SpeechRecognitionResult r) =>
          onText(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
          partialResults: true, listenMode: ListenMode.dictation),
    );
    return true;
  }

  Future<void> stop() => _stt.stop();

  Future<void> speak(String text) async {
    await _initTts();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() => _tts.stop();
}
