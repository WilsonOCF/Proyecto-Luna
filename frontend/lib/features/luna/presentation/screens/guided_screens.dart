import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/voice/voice_service.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

// ─────────────────────────── Sesión guiada ───────────────────────────
/// Escaneo corporal, estiramientos, caminata: pasos con temporizador que Luna
/// lee en voz alta. Al terminar vuelve a la pantalla anterior (que pregunta
/// "¿y ahora cómo te sientes?").
class GuidedSessionScreen extends StatefulWidget {
  final ContentItemEntity item;
  const GuidedSessionScreen({super.key, required this.item});

  @override
  State<GuidedSessionScreen> createState() => _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends State<GuidedSessionScreen> {
  final VoiceService _voice = sl<VoiceService>();
  Timer? _timer;
  int _step = 0;
  int _left = 0;
  bool _paused = false;
  bool _voiceOn = true;

  List<Map<String, dynamic>> get _steps => widget.item.steps;
  int _secs(int i) => (_steps[i]['seconds'] as num?)?.toInt() ?? 20;
  String _text(int i) => (_steps[i]['text'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    if (_steps.isNotEmpty) _go(0);
  }

  void _go(int i) {
    _timer?.cancel();
    if (i >= _steps.length) {
      _voice.stopSpeaking();
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _step = i;
      _left = _secs(i);
    });
    if (_voiceOn) _voice.speak(_text(i));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_paused) return;
      if (_left <= 1) {
        _go(_step + 1);
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voice.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _steps.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: _voiceOn ? 'Silenciar a Luna' : 'Que Luna lo lea',
            icon: Icon(
                _voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded),
            onPressed: () {
              setState(() => _voiceOn = !_voiceOn);
              _voiceOn ? _voice.speak(_text(_step)) : _voice.stopSpeaking();
            },
          ),
        ],
      ),
      body: total == 0
          ? const Center(child: Text('Esta sesión no tiene pasos.'))
          : Padding(
              padding: EdgeInsets.all(AppSpacing.horizontalPaddingLg),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / total,
                      minHeight: 8,
                      color: context.extra.primaryColor,
                      backgroundColor:
                          (context.extra.primaryColor ?? AppColors.primary)
                              .withValues(alpha: 0.13),
                    ),
                  ),
                  const Spacer(),
                  Kawaii(widget.item.illustration, size: 130),
                  const SizedBox(height: 18),
                  Text(
                    _text(_step),
                    textAlign: TextAlign.center,
                    style: ThemeTextStyles.editorialHeadline(context,
                        fontSize: 23),
                  ),
                  const SizedBox(height: 14),
                  Text('Paso ${_step + 1} de $total · $_left s',
                      style: ThemeTextStyles.labelMedium(context)
                          .copyWith(color: context.extra.secondaryTextColor)),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        iconSize: 30,
                        onPressed: _step == 0 ? null : () => _go(_step - 1),
                        icon: const Icon(Icons.skip_previous_rounded),
                      ),
                      const SizedBox(width: 16),
                      IconButton.filled(
                        iconSize: 40,
                        style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryButtonFill),
                        onPressed: () => setState(() => _paused = !_paused),
                        icon: Icon(
                            _paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      IconButton.filledTonal(
                        iconSize: 30,
                        onPressed: () => _go(_step + 1),
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────── Historia para dormir ───────────────────────────
class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final VoiceService _voice = sl<VoiceService>();
  bool _reading = false;

  @override
  void dispose() {
    _voice.stopSpeaking();
    super.dispose();
  }

  void _toggle(StoryEntity s) {
    setState(() => _reading = !_reading);
    _reading
        ? _voice.speak('${s.title}. ${s.paragraphs.join(' ')}')
        : _voice.stopSpeaking();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<StoryCubit>()..load(),
        child: Scaffold(
          appBar: AppBar(
              title: const Text('Historia para dormir'),
              backgroundColor: Colors.transparent,
              elevation: 0),
          body: BlocBuilder<StoryCubit, LunaLoad<StoryEntity>>(
            builder: (context, state) => switch (state) {
              LunaLoading() => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(kLunaImage, width: 90),
                      const SizedBox(height: 10),
                      Text('Luna está escribiendo tu historia…',
                          style: ThemeTextStyles.bodyMedium(context)),
                      const SizedBox(height: 12),
                      const CircularProgressIndicator(),
                    ],
                  ),
                ),
              LunaFailed(:final message) => LunaErrorView(
                  message: message, onRetry: context.read<StoryCubit>().load),
              LunaLoaded(:final data) => ListView(
                  padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg,
                      0, AppSpacing.horizontalPaddingLg, 40),
                  children: [
                    const Center(child: Kawaii('moon', size: 90)),
                    Text(data.title,
                        textAlign: TextAlign.center,
                        style: ThemeTextStyles.editorialHeadline(context,
                            fontSize: 26)),
                    const SizedBox(height: 14),
                    LunaPrimaryButton(
                      label: _reading ? 'Detener' : 'Escuchar a Luna',
                      icon: _reading
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      onPressed: () => _toggle(data),
                    ),
                    const SizedBox(height: 16),
                    for (final p in data.paragraphs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(p,
                            style: ThemeTextStyles.bodyLarge(context)
                                .copyWith(height: 1.6)),
                      ),
                    TextButton.icon(
                      onPressed: () {
                        _voice.stopSpeaking();
                        setState(() => _reading = false);
                        context.read<StoryCubit>().load();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Otra historia'),
                    ),
                  ],
                ),
            },
          ),
        ),
      );
}

// ─────────────────────────── Dosis de risa ───────────────────────────
