import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

const _stressOptions = [
  'Exámenes',
  'Trabajo',
  'Dormir mal',
  'Familia',
  'Soledad',
  'Dinero',
  'El futuro'
];
const _likeOptions = [
  'Películas',
  'Ciencia ficción',
  'Música lo-fi',
  'Mascotas',
  'Videojuegos',
  'Deportes',
  'Salir con amigos',
  'Leer'
];
const _hourOptions = [
  ('Mañana · 8 am', 8),
  ('Tarde · 6 pm', 18),
  ('Noche · 9 pm', 21)
];

/// "Conocer a Luna": Luna se presenta y hace 4 preguntas en forma de chat.
/// Lo que respondes se guarda como sus primeros recuerdos.
class LunaOnboardingScreen extends StatefulWidget {
  final String suggestedName;
  const LunaOnboardingScreen({super.key, this.suggestedName = ''});

  @override
  State<LunaOnboardingScreen> createState() => _LunaOnboardingScreenState();
}

class _LunaOnboardingScreenState extends State<LunaOnboardingScreen> {
  int _step = 0;
  late final TextEditingController _name =
      TextEditingController(text: widget.suggestedName);
  final Set<String> _stress = {};
  final Set<String> _likes = {};
  int _hour = 21;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _nick => _name.text.trim().isEmpty ? 'amigo' : _name.text.trim();

  List<String> get _questions => [
        '¡Hola! Soy Luna. Voy a acompañarte, y lo que me cuentes lo recordaré para preguntarte después. ¿Cómo te llamo?',
        'Encantada, $_nick. ¿Qué te tiene estresado últimamente?',
        '¿Y qué te gusta? Así sabré qué recomendarte.',
        '¿A qué hora quieres que te escriba para ver cómo estás?',
      ];

  String _answer(int i) => switch (i) {
        0 => _nick,
        1 => _stress.isEmpty ? 'Prefiero no decirlo' : _stress.join(', '),
        2 => _likes.isEmpty ? 'Saltar' : _likes.join(', '),
        _ => _hourOptions.firstWhere((h) => h.$2 == _hour).$1,
      };

  void _next() => setState(() => _step++);

  void _finish(BuildContext context) =>
      context.read<LunaOnboardingCubit>().submit(
            OnboardingAnswers(
              nickname: _name.text.trim(),
              stressors: _stress.toList(),
              likes: _likes.toList(),
              checkinHour: _hour,
            ),
          );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LunaOnboardingCubit>(),
      child: BlocConsumer<LunaOnboardingCubit, OnboardingStatus>(
        listener: (context, status) {
          if (status is OnboardingError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(status.message)));
          }
        },
        builder: (context, status) => Scaffold(
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 12,
                  AppSpacing.horizontalPaddingLg, 30),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 24,
                        height: 5,
                        decoration: BoxDecoration(
                          color: i <= _step
                              ? context.extra.primaryColor
                              : context.extra.borderColor,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                    child:
                        Image.asset(kLunaImage, width: _step == 0 ? 120 : 76)),
                const SizedBox(height: 8),
                for (var i = 0; i < _step && i < 4; i++) ...[
                  _bubble(context, _questions[i], luna: true),
                  _bubble(context, _answer(i), luna: false),
                ],
                if (status is OnboardingSaved)
                  ..._done(context)
                else if (_step < 4)
                  ..._current(context, status),
                if (status is! OnboardingSaved)
                  Center(
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Saltar presentación'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _current(BuildContext context, OnboardingStatus status) {
    final q = _bubble(context, _questions[_step], luna: true);
    switch (_step) {
      case 0:
        return [
          q,
          TextField(
              controller: _name,
              maxLength: 60,
              decoration: const InputDecoration(hintText: 'Tu nombre o apodo')),
          LunaPrimaryButton(label: 'Siguiente', onPressed: _next),
        ];
      case 1:
      case 2:
        final options = _step == 1 ? _stressOptions : _likeOptions;
        final selected = _step == 1 ? _stress : _likes;
        return [
          q,
          Wrap(
            spacing: 6,
            runSpacing: 2,
            children: [
              for (final o in options)
                FilterChip(
                  label: Text(o),
                  selected: selected.contains(o),
                  onSelected: (v) =>
                      setState(() => v ? selected.add(o) : selected.remove(o)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          LunaPrimaryButton(label: 'Siguiente', onPressed: _next),
        ];
      default:
        return [
          q,
          Wrap(
            spacing: 6,
            children: [
              for (final (label, h) in _hourOptions)
                ChoiceChip(
                    label: Text(label),
                    selected: _hour == h,
                    onSelected: (_) => setState(() => _hour = h)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Te escribiré máximo una vez al día y nunca de madrugada. Puedes cambiarlo en Perfil.',
            style: ThemeTextStyles.bodySmall(context)
                .copyWith(color: context.extra.secondaryTextColor),
          ),
          const SizedBox(height: 10),
          LunaPrimaryButton(
              label: 'Listo',
              loading: status is OnboardingSaving,
              onPressed: () => _finish(context)),
        ];
    }
  }

  List<Widget> _done(BuildContext context) {
    final items = [
      ..._stress.map((s) => 'Te estresa: $s'),
      ..._likes.map((l) => 'Te gusta: $l'),
    ];
    return [
      LunaCard(
        child: Column(
          children: [
            Text('¡Listo, $_nick!',
                style: ThemeTextStyles.editorialHeadline(context)),
            const SizedBox(height: 4),
            Text(
              'Ya recuerdo esto de ti. Puedes verlo o borrarlo cuando quieras en Perfil.',
              textAlign: TextAlign.center,
              style: ThemeTextStyles.bodySmall(context)
                  .copyWith(color: context.extra.secondaryTextColor),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final i in items.isEmpty ? ['Tu nombre: $_nick'] : items)
                  Chip(label: Text(i)),
              ],
            ),
            const SizedBox(height: 12),
            LunaPrimaryButton(
                label: 'Empezar con Luna', onPressed: () => context.pop(true)),
          ],
        ),
      ),
    ];
  }

  Widget _bubble(BuildContext context, String text, {required bool luna}) =>
      Align(
        alignment: luna ? Alignment.centerLeft : Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            color:
                luna ? AppColors.primaryContainer : context.extra.primaryColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(luna ? 6 : 20),
              bottomRight: Radius.circular(luna ? 20 : 6),
            ),
          ),
          child: Text(
            text,
            style: ThemeTextStyles.bodyMedium(context).copyWith(
                color: luna ? AppColors.sunriseOnBackground : Colors.white),
          ),
        ),
      );
}
