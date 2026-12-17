import 'package:lueur/features/home/presentation/cubit/mood_cubit.dart';
import 'package:lueur/core/injection/injection.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/constants/app_sizes.dart';
import 'package:lueur/core/models/mood_type.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/bouncy_tap.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/screens/activities_screen.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

/// Tarjeta de saludo de Inicio: Luna es la protagonista (como en el mockup).
class LunaHeroCard extends StatelessWidget {
  final String userName;
  const LunaHeroCard({super.key, required this.userName});

  static String greeting(DateTime now) {
    final h = now.hour;
    if (h >= 5 && h < 12) return 'Buenos días';
    if (h >= 12 && h < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final firstName = userName.trim().split(' ').first;
    return BlocBuilder<LunaHomeCubit, LunaLoad<LunaHomeData>>(
      builder: (context, state) {
        var line = 'Estoy aquí cuando quieras hablar.';
        if (state is LunaLoaded<LunaHomeData>) {
          final d = state.data;
          final name =
              d.profile.nickname.isNotEmpty ? d.profile.nickname : firstName;
          if (d.followUps.isNotEmpty &&
              d.followUps.first.memoryText.isNotEmpty) {
            line =
                'Hoy me quedé pensando en esto: ${d.followUps.first.memoryText.toLowerCase()}.';
          } else if (d.profile.memoriesCount > 0) {
            line = 'Me acuerdo de lo que me contaste. ¿Cómo va tu día?';
          }
          return _card(
              context, isDark, '${greeting(DateTime.now())}, $name ⭐', line);
        }
        return _card(
            context, isDark, '${greeting(DateTime.now())}, $firstName ⭐', line);
      },
    );
  }

  Widget _card(BuildContext context, bool isDark, String title, String line) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      constraints: const BoxConstraints(minHeight: 150),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [AppColors.lunaHeroDarkStart, AppColors.lunaHeroDarkEnd]
              : const [
                  AppColors.greetingGradientStart,
                  AppColors.greetingGradientEnd
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.greetingGradientStart.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ThemeTextStyles.editorialHeadline(
                    context,
                    fontSize: 22,
                    color: AppColors.whiteTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  line,
                  style: ThemeTextStyles.bodySmall(context).copyWith(
                    color: AppColors.whiteTextColor.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const _BobbingLuna(),
        ],
      ),
    );
  }
}

/// Luna flotando suavemente, como en el mockup.
class _BobbingLuna extends StatefulWidget {
  const _BobbingLuna();

  @override
  State<_BobbingLuna> createState() => _BobbingLunaState();
}

class _BobbingLunaState extends State<_BobbingLuna>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -5 * Curves.easeInOut.transform(_c.value)),
          child: child,
        ),
        child: Image.asset(kLunaImage, width: 118),
      );
}

/// "¿Cómo te sientes ahora?": tocar una carita abre el chat con Luna.
class LunaMoodQuickRow extends StatelessWidget {
  const LunaMoodQuickRow({super.key});

  static const moods = [
    MoodType.happy,
    MoodType.calm,
    MoodType.neutral,
    MoodType.sad,
    MoodType.anxious,
    MoodType.angry,
  ];

  static void openChat(BuildContext context, MoodType mood) {
    context.push(AppRoutes.chat, extra: {
      'userId': currentUserId(context),
      'emoji': mood.emoji,
    });
  }

  /// Lo que Luna dice primero según la carita elegida.
  static const _greetings = {
    MoodType.happy:
        '¡Qué bonito verte así! 😊 Lo anoté en tu diario. ¿Qué salió bien hoy? Cuéntame para celebrarlo juntos.',
    MoodType.calm:
        'Qué rico sentirse tranquilo 🌿 Ya lo guardé en tu diario. ¿Qué te ayudó a estar así hoy?',
    MoodType.neutral:
        'Un día normal, ¿no? Lo anoté en tu diario. ¿Hay algo que te ronde la cabeza o solo pasabas a saludar?',
    MoodType.sad:
        'Lo siento, se nota que hoy pesa un poco 💜 Lo guardé en tu diario. Estoy aquí: ¿quieres contarme qué pasó? Si prefieres, también podemos respirar juntos un minuto.',
    MoodType.anxious:
        'Uy, se te nota tenso. Lo anoté en tu diario. ¿Quieres contarme qué te preocupa o prefieres que respiremos juntos un minuto primero?',
    MoodType.angry:
        'Entiendo, hay días que dan rabia. Ya lo guardé en tu diario. Suéltalo aquí, sin filtro: ¿qué pasó?',
  };

  static const _labels = {
    MoodType.happy: 'Me siento bien',
    MoodType.calm: 'Me siento tranquilo',
    MoodType.neutral: 'Me siento normal',
    MoodType.sad: 'Me siento triste',
    MoodType.anxious: 'Me siento ansioso',
    MoodType.angry: 'Me siento enojado',
  };

  /// Tocar una carita: guarda el ánimo en el Diario y abre el chat con
  /// Luna hablando primero según cómo te sientes.
  static Future<void> pickMood(BuildContext context, MoodType mood) async {
    final router = GoRouter.of(context);
    final userId = currentUserId(context);
    await sl<MoodCubit>().addLocalEntry(
      emoji: mood.emoji,
      thoughts: _labels[mood] ?? 'Registré mi ánimo',
    );
    unawaited(router.push(AppRoutes.chat, extra: {
      'userId': userId,
      'emoji': mood.emoji,
      'history': [
        {
          'role': 'assistant',
          'content': _greetings[mood] ?? '¿Cómo estás? Cuéntame.'
        },
      ],
    }));
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.extra.primaryColor ?? AppColors.primary;
    const names = {
      MoodType.happy: 'Bien',
      MoodType.calm: 'Tranquilo',
      MoodType.neutral: 'Normal',
      MoodType.sad: 'Triste',
      MoodType.anxious: 'Ansioso',
      MoodType.angry: 'Enojado',
    };
    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: moods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => BouncyTap(
          onTap: () => pickMood(context, moods[i]),
          child: Container(
            width: 92,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
              border: Border.all(
                  color: context.extra.borderColor ?? Colors.transparent),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(moods[i].assetPath, width: 72, height: 72),
                const SizedBox(height: 6),
                Text(
                  names[moods[i]] ?? '',
                  style: ThemeTextStyles.labelMedium(context).copyWith(
                    color: context.extra.primaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
