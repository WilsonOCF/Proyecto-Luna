import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

/// "Mensajes de Luna": hora del seguimiento, horas de silencio y persona de confianza.
class LunaSettingsScreen extends StatelessWidget {
  const LunaSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<LunaSettingsCubit>()..load(),
        child: Scaffold(
          appBar: AppBar(
              title: const Text('Mensajes de Luna'),
              backgroundColor: Colors.transparent,
              elevation: 0),
          body: LunaAuthGate(
            allowGuests: true,
            message: 'Con cuenta, Luna puede escribirte para saber cómo estás.',
            child: BlocBuilder<LunaSettingsCubit, LunaLoad<LunaProfileEntity>>(
              builder: (context, state) => switch (state) {
                LunaLoading() =>
                  const Center(child: CircularProgressIndicator()),
                LunaFailed(:final message) => LunaErrorView(
                    message: message,
                    onRetry: context.read<LunaSettingsCubit>().load),
                LunaLoaded(:final data) => _SettingsForm(profile: data),
              },
            ),
          ),
        ),
      );
}

class _SettingsForm extends StatefulWidget {
  final LunaProfileEntity profile;
  const _SettingsForm({required this.profile});

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late int _hour = widget.profile.checkinHour;
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.trustedContactName);
  late final TextEditingController _phone =
      TextEditingController(text: widget.profile.trustedContactPhone);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await context.read<LunaSettingsCubit>().save({
      'checkin_hour': _hour,
      'trusted_contact_name': _name.text.trim(),
      'trusted_contact_phone': _phone.text.trim(),
    });
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            ok ? 'Guardado 💜' : 'No se pudo guardar, inténtalo otra vez')));
  }

  @override
  Widget build(BuildContext context) {
    final muted = ThemeTextStyles.bodySmall(context)
        .copyWith(color: context.extra.secondaryTextColor);
    return ListView(
      padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
          AppSpacing.horizontalPaddingLg, 40),
      children: [
        LunaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¿A qué hora te escribo?',
                  style: ThemeTextStyles.titleSmall(context)),
              Text(
                  'Luna te escribe como máximo una vez al día, solo si tiene algo que preguntarte.',
                  style: muted),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (label, h) in [
                    ('Mañana · 8 am', 8),
                    ('Tarde · 6 pm', 18),
                    ('Noche · 9 pm', 21)
                  ])
                    ChoiceChip(
                        label: Text(label),
                        selected: _hour == h,
                        onSelected: (_) => setState(() => _hour = h)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                  'Silencio de ${widget.profile.quietStart}:00 a ${widget.profile.quietEnd}:00. Nunca te escribe de madrugada.',
                  style: muted),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LunaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Persona de confianza',
                  style: ThemeTextStyles.titleSmall(context)),
              Text('Aparece en "Ayuda ahora" para llamarla con un toque.',
                  style: muted),
              TextField(
                  controller: _name,
                  decoration:
                      const InputDecoration(labelText: 'Nombre (p. ej. Mamá)')),
              TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LunaPrimaryButton(label: 'Guardar', loading: _saving, onPressed: _save),
      ],
    );
  }
}
