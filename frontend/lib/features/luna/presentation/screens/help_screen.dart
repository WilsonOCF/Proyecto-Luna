import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/bouncy_tap.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Ayuda ahora": siempre funciona, incluso sin conexión (hay números de respaldo).
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _call(BuildContext context, String number) async {
    final ok = await launchUrl(Uri(scheme: 'tel', path: number));
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Marca el $number desde tu teléfono.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HelpCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
            title: const Text('Ayuda ahora'),
            backgroundColor: Colors.transparent,
            elevation: 0),
        body: BlocBuilder<HelpCubit, HelpData>(
          builder: (context, data) => ListView(
            padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
                AppSpacing.horizontalPaddingLg, 40),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: AppColors.pastelPeriwinkle,
                    borderRadius: BorderRadius.circular(26)),
                child: Column(
                  children: [
                    Image.asset(kLunaImage, width: 86),
                    Text('Estoy aquí contigo',
                        style: ThemeTextStyles.editorialHeadline(context,
                            fontSize: 25,
                            color: AppColors.sunriseOnBackground)),
                    const SizedBox(height: 4),
                    Text(
                      'No tienes que pasar por esto solo. Elige lo que necesites ahora mismo.',
                      textAlign: TextAlign.center,
                      style: ThemeTextStyles.bodyMedium(context)
                          .copyWith(color: AppColors.sunriseOnBackground),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              for (final line in data.lines)
                _HelpOption(
                  icon: line.isEmergency
                      ? Icons.emergency_rounded
                      : Icons.call_rounded,
                  title: line.isEmergency
                      ? 'Emergencias · ${line.name} ${line.number}'
                      : 'Llamar a la ${line.name}',
                  subtitle: line.description,
                  strong: !line.isEmergency,
                  onTap: () => _call(context, line.number),
                ),
              _HelpOption(
                icon: Icons.favorite_rounded,
                title: data.trustedName.isEmpty
                    ? 'Elegir a mi persona de confianza'
                    : 'Llamar a ${data.trustedName}',
                subtitle: data.trustedName.isEmpty
                    ? 'Se configura en Perfil › Mensajes de Luna'
                    : 'Tu persona de confianza',
                onTap: () => data.trustedPhone.isEmpty
                    ? context.push(AppRoutes.lunaSettings)
                    : _call(context, data.trustedPhone),
              ),
              _HelpOption(
                kawaii: 'calm',
                title: 'Respirar conmigo · 1 minuto',
                subtitle: 'Luna te guía paso a paso',
                onTap: () => context.push(AppRoutes.breathing,
                    extra: {'emoji': '😔', 'thoughts': ''}),
              ),
              _HelpOption(
                kawaii: 'tree',
                title: 'Volver al presente (5-4-3-2-1)',
                subtitle: 'Para cuando todo da vueltas',
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('5-4-3-2-1'),
                    content: const Text(
                        'Nombra en voz baja:\n\n5 cosas que ves\n4 cosas que puedes tocar\n3 cosas que oyes\n2 cosas que hueles\n1 cosa que saboreas\n\nRespira despacio entre cada una.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Listo'))
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Luna te acompaña, pero no reemplaza a un profesional.',
                textAlign: TextAlign.center,
                style: ThemeTextStyles.labelSmall(context)
                    .copyWith(color: context.extra.secondaryTextColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpOption extends StatelessWidget {
  final IconData? icon;
  final String? kawaii;
  final String title;
  final String subtitle;
  final bool strong;
  final VoidCallback onTap;
  const _HelpOption(
      {this.icon,
      this.kawaii,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.strong = false});

  @override
  Widget build(BuildContext context) {
    final fg = strong ? Colors.white : context.extra.primaryTextColor;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: BouncyTap(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: strong
                ? AppColors.lunaHelpRed
                : context.extra.cardBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: strong
                    ? AppColors.lunaHelpRed
                    : (context.extra.borderColor ?? Colors.transparent)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: strong
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.lunaHelpRedSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: kawaii != null
                    ? Kawaii(kawaii!, size: 38)
                    : Icon(icon,
                        color: strong ? Colors.white : AppColors.lunaHelpRed),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: ThemeTextStyles.titleSmall(context)
                            .copyWith(color: fg)),
                    Text(subtitle,
                        style: ThemeTextStyles.labelSmall(context).copyWith(
                            color: strong
                                ? const Color(0xFFFFD9D4)
                                : context.extra.secondaryTextColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón "Ayuda" para cabeceras (Inicio, chat).
class LunaHelpButton extends StatelessWidget {
  const LunaHelpButton({super.key});

  @override
  Widget build(BuildContext context) => BouncyTap(
        onTap: () => context.push(AppRoutes.lunaHelp),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
              color: AppColors.lunaHelpRedSoft,
              borderRadius: BorderRadius.circular(99)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.support_rounded,
                  size: 18, color: AppColors.lunaHelpRed),
              const SizedBox(width: 4),
              Text('Ayuda',
                  style: ThemeTextStyles.labelMedium(context).copyWith(
                      color: AppColors.lunaHelpRed,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}
