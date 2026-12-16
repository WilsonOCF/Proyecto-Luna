import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/presentation/cubit/sounds_cubit.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

const _sounds = [
  ('lluvia', 'Lluvia', 'rain', AppColors.lunaTileSky),
  ('olas', 'Olas', 'wave', AppColors.lunaTileSky),
  ('fogata', 'Fogata', 'fire', AppColors.lunaTileApricot),
  ('bosque', 'Bosque', 'tree', AppColors.lunaTileSage),
  ('viento', 'Viento', 'wind', AppColors.lunaTileLilac),
];

/// Mezclador de sonidos relajantes (como en el mockup). Funciona sin internet.
class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<SoundsCubit>(),
        child: Scaffold(
          appBar: AppBar(
              title: const Text('Sonidos relajantes'),
              backgroundColor: Colors.transparent,
              elevation: 0),
          body: BlocBuilder<SoundsCubit, SoundsState>(
            builder: (context, s) {
              final cubit = context.read<SoundsCubit>();
              return ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
                    AppSpacing.horizontalPaddingLg, 32),
                children: [
                  LunaCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Kawaii('rain', size: 54),
                            SizedBox(width: 4),
                            Kawaii('fire', size: 54)
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Tu mezcla para descansar',
                            style: ThemeTextStyles.titleMedium(context)),
                        Text(
                          'Mezcla los sonidos a tu gusto. Luna recuerda tu mezcla.',
                          textAlign: TextAlign.center,
                          style: ThemeTextStyles.bodySmall(context).copyWith(
                              color: context.extra.secondaryTextColor),
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: cubit.toggle,
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: const BoxDecoration(
                                color: AppColors.primaryButtonFill,
                                shape: BoxShape.circle),
                            child: Icon(
                                s.playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 40),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.playing
                              ? (s.remaining == null
                                  ? 'Sonando sin límite'
                                  : 'Se apaga en ${_fmt(s.remaining!)}')
                              : 'Apagar en',
                          style: ThemeTextStyles.bodySmall(context).copyWith(
                              color: context.extra.secondaryTextColor),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final m in [15, 30, 60, 0])
                              ChoiceChip(
                                label: Text(m == 0 ? 'Sin límite' : '$m min'),
                                selected: s.timerMinutes == m,
                                onSelected: (_) => cubit.setTimer(m),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LunaCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(
                      children: [
                        for (final (id, name, ill, color) in _sounds)
                          _SoundRow(
                            name: name,
                            illustration: ill,
                            color: color,
                            value: s.volumes[id] ?? 0,
                            onChanged: (v) => cubit.setVolume(id, v),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Funcionan sin internet. Al salir te preguntaré cómo te sientes.',
                    textAlign: TextAlign.center,
                    style: ThemeTextStyles.labelSmall(context)
                        .copyWith(color: context.extra.secondaryTextColor),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _SoundRow extends StatelessWidget {
  final String name;
  final String illustration;
  final Color color;
  final double value;
  final ValueChanged<double> onChanged;
  const _SoundRow(
      {required this.name,
      required this.illustration,
      required this.color,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Opacity(
              opacity: value > 0 ? 1 : 0.45,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(18)),
                alignment: Alignment.center,
                child: Kawaii(illustration, size: 42),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: Text(name,
                              style: ThemeTextStyles.titleSmall(context))),
                      Text('${(value * 100).round()}%',
                          style: ThemeTextStyles.labelSmall(context).copyWith(
                              color: context.extra.secondaryTextColor)),
                    ],
                  ),
                  Slider(
                      value: value,
                      onChanged: onChanged,
                      activeColor: context.extra.primaryColor),
                ],
              ),
            ),
          ],
        ),
      );
}
