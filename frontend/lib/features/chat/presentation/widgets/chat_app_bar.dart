import 'package:flutter/material.dart';
import 'package:lueur/core/voice/voice_service.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/styling/app_assets.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/app_top_bar.dart';
import 'package:lueur/l10n/app_localizations.dart';

/// Chat screen's app bar — back button + Luna avatar/name title.
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = context.extra;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return AppTopBar(
      actions: [
        ValueListenableBuilder<bool>(
          valueListenable: sl<VoiceService>().autoSpeak,
          builder: (context, on, _) => IconButton(
            tooltip: on
                ? 'Modo voz activado'
                : 'Modo voz: Luna te responde en voz alta',
            icon: Icon(
              on ? Icons.graphic_eq_rounded : Icons.volume_off_rounded,
              color: on ? cs.primary : extra.secondaryTextColor,
            ),
            onPressed: () {
              final v = sl<VoiceService>();
              v.autoSpeak.value = !v.autoSpeak.value;
              if (!v.autoSpeak.value) v.stopSpeaking();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    v.autoSpeak.value
                        ? 'Modo voz: Luna leerá sus respuestas en voz alta'
                        : 'Modo voz desactivado',
                  ),
                ),
              );
            },
          ),
        ),
        IconButton(
          tooltip: 'Ayuda ahora',
          icon: const Icon(Icons.support_rounded, color: AppColors.lunaHelpRed),
          onPressed: () => context.push(AppRoutes.lunaHelp),
        ),
      ],
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36.w,
            height: 36.h,
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Image.asset(AppAssets.lunaCharacter, fit: BoxFit.contain),
          ),
          SizedBox(width: AppSpacing.spaceSm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.lunaName,
                style: ThemeTextStyles.titleMedium(context)
                    .copyWith(color: cs.primary),
              ),
              Text(
                l10n.lunaAiSubtitle,
                style: ThemeTextStyles.captionSmall(context)
                    .copyWith(color: extra.secondaryTextColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
