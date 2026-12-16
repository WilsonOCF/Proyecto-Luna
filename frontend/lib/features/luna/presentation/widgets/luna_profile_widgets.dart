import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

/// Accesos de Luna en Perfil: memoria, mensajes y ayuda.
class LunaProfileLinks extends StatelessWidget {
  const LunaProfileLinks({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          _LinkCard(
            icon: Icons.psychology_rounded,
            title: 'Lo que Luna recuerda',
            subtitle: 'Ver, corregir o borrar tus recuerdos',
            onTap: () => context.push(AppRoutes.lunaMemory),
          ),
          _LinkCard(
            icon: Icons.notifications_rounded,
            title: 'Mensajes de Luna',
            subtitle: 'Hora del seguimiento y persona de confianza',
            onTap: () => context.push(AppRoutes.lunaSettings),
          ),
          _LinkCard(
            icon: Icons.music_note_rounded,
            title: 'Spotify',
            subtitle: 'Conecta tu cuenta para que Luna te ponga música',
            onTap: () => context.push(AppRoutes.lunaMusic),
          ),
          _LinkCard(
            icon: Icons.support_rounded,
            title: 'Ayuda inmediata',
            subtitle: 'Líneas de ayuda y tu persona de confianza',
            color: AppColors.lunaHelpRed,
            onTap: () => context.push(AppRoutes.lunaHelp),
          ),
        ],
      );
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final VoidCallback onTap;
  const _LinkCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: LunaCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: color ?? context.extra.primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: ThemeTextStyles.titleSmall(context)
                            .copyWith(color: color)),
                    Text(subtitle,
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: context.extra.primaryColor),
            ],
          ),
        ),
      );
}

/// "Lo que te funciona" en el Diario: barras según los antes/después.
class WhatWorksCard extends StatelessWidget {
  const WhatWorksCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<WhatWorksCubit>()..load(),
        child: BlocBuilder<WhatWorksCubit, LunaLoad<List<WhatWorksEntity>>>(
          builder: (context, state) {
            if (state is! LunaLoaded<List<WhatWorksEntity>>)
              return const SizedBox.shrink();
            final rows = state.data.take(5).toList();
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: LunaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LunaTag('Lo que te funciona',
                        icon: Icons.trending_up_rounded),
                    const SizedBox(height: 6),
                    if (rows.isEmpty)
                      Text(
                        'Haz alguna actividad y cuéntale a Luna cómo te sentiste antes y después. Aquí verás qué te ayuda más.',
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor),
                      )
                    else ...[
                      Text(
                        'Según tus caritas de antes y después',
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor),
                      ),
                      const SizedBox(height: 6),
                      for (final r in rows)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              SizedBox(
                                  width: 120,
                                  child: Text(r.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          ThemeTextStyles.bodySmall(context))),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: r.rate.clamp(0.04, 1.0),
                                    minHeight: 10,
                                    color: context.extra.primaryColor,
                                    backgroundColor:
                                        (context.extra.primaryColor ??
                                                AppColors.primary)
                                            .withValues(alpha: 0.13),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 44,
                                child: Text(
                                  '${(r.rate * 100).round()}%',
                                  textAlign: TextAlign.right,
                                  style: ThemeTextStyles.labelSmall(context)
                                      .copyWith(
                                          color:
                                              context.extra.secondaryTextColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        '% de veces que te sentiste mejor después.',
                        style: ThemeTextStyles.labelSmall(context)
                            .copyWith(color: context.extra.secondaryTextColor),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      );
}
