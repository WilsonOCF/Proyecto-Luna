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

  @override
  Widget build(BuildContext context) {
    final primary = context.extra.primaryColor ?? AppColors.primary;
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: moods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => BouncyTap(
          onTap: () => openChat(context, moods[i]),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
              border: Border.all(
                  color: context.extra.borderColor ?? Colors.transparent),
            ),
            alignment: Alignment.center,
            child: Image.asset(moods[i].assetPath, width: 46, height: 46),
          ),
        ),
      ),
    );
  }
}
