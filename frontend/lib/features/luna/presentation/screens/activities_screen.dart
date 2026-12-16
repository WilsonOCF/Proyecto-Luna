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
import 'package:lueur/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_state.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/activity_launcher.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

String currentUserId(BuildContext context) {
  final s = sl<AuthCubit>().state;
  return s is AuthAuthenticated ? s.user.id : '';
}

/// Pestaña Actividades: organizada por "¿qué necesitas ahora?".
class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = !lunaAvailable();
    return BlocProvider(
      create: (_) {
        final c = sl<RecommendationsCubit>();
        if (!isGuest) c.load();
        return c;
      },
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
              AppSpacing.horizontalPaddingLg, lunaBottomInset(context)),
          children: [
            const LunaScreenTitle('Actividades',
                trailing: ProfileAvatarButton()),
            if (!isGuest) const _SuggestionsCard() else _GuestSuggestions(),
            const LunaSectionTitle('¿Qué necesitas ahora?'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.35,
              children: [for (final m in needMetas) _NeedTile(meta: m)],
            ),
            const SizedBox(height: 10),
            _WideTile(
              illustration: 'together',
              title: 'Estar con alguien',
              subtitle: 'Planes con gente que comparte tus gustos',
              color: AppColors.lunaTileMint,
              onTap: () => context.go(AppRoutes.plans),
            ),
            const LunaSectionTitle('Sonidos y música'),
            LunaCard(
              child: Column(
                children: [
                  LunaSuggestionRow(
                    illustration: 'rain',
                    background: AppColors.lunaTileSky,
                    title: 'Sonidos relajantes',
                    subtitle: 'Lluvia, olas, fogata',
                    onTap: () => context.push(AppRoutes.lunaSounds),
                  ),
                  LunaSuggestionRow(
                    illustration: 'note',
                    background: AppColors.lunaTileLilac,
                    title: 'Tu música con Luna',
                    subtitle:
                        'Playlists para estudiar, dormir o subir el ánimo',
                    onTap: () => context.push(AppRoutes.lunaMusic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionsCard extends StatelessWidget {
  const _SuggestionsCard();

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      child:
          BlocBuilder<RecommendationsCubit, LunaLoad<List<ContentItemEntity>>>(
        builder: (context, state) {
          final cubit = context.read<RecommendationsCubit>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LunaTag('Luna te sugiere', icon: Icons.nightlight_round),
              const SizedBox(height: 6),
              switch (state) {
                LunaLoading() => const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator())),
                LunaFailed(:final message) =>
                  LunaErrorView(message: message, onRetry: cubit.load),
                LunaLoaded(:final data) when data.isEmpty => Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                        'Aún no tengo sugerencias. Cuéntame cómo estás y aprenderé 💜',
                        style: ThemeTextStyles.bodySmall(context))),
                LunaLoaded(:final data) => Column(
                    children: [
                      for (final item in data)
                        GestureDetector(
                          onLongPress: () => showActivityOptions(context, item,
                              onFeedback: cubit.sendFeedback),
                          child: LunaSuggestionRow(
                            illustration: item.illustration,
                            background: AppColors.lunaTilePeach,
                            title: item.title,
                            subtitle: '${item.durationMin} min · ${item.why}',
                            onTap: () => launchLunaActivity(context, item,
                                userId: currentUserId(context),
                                onFeedback: cubit.sendFeedback),
                          ),
                        ),
                    ],
                  ),
              },
            ],
          );
        },
      ),
    );
  }
}

class _GuestSuggestions extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LunaCard(
        child: Row(
          children: [
            const Icon(Icons.lock_rounded, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Con una cuenta, Luna elige actividades según lo que sabe de ti.',
                style: ThemeTextStyles.bodySmall(context)
                    .copyWith(color: context.extra.secondaryTextColor),
              ),
            ),
          ],
        ),
      );
}

class _NeedTile extends StatelessWidget {
  final NeedMeta meta;
  const _NeedTile({required this.meta});

  @override
  Widget build(BuildContext context) => BouncyTap(
        onTap: () => context.push(AppRoutes.lunaNeed, extra: meta.need),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: meta.color, borderRadius: BorderRadius.circular(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kawaii(meta.illustration, size: 52),
              const Spacer(),
              Text(meta.title,
                  style: ThemeTextStyles.titleSmall(context)
                      .copyWith(color: AppColors.sunriseOnBackground)),
              Text(meta.subtitle,
                  style: ThemeTextStyles.labelSmall(context).copyWith(
                      color: AppColors.sunriseOnBackground
                          .withValues(alpha: 0.7))),
            ],
          ),
        ),
      );
}

class _WideTile extends StatelessWidget {
  final String illustration;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _WideTile(
      {required this.illustration,
      required this.title,
      required this.subtitle,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => BouncyTap(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              Kawaii(illustration, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: ThemeTextStyles.titleSmall(context)
                            .copyWith(color: AppColors.sunriseOnBackground)),
                    Text(subtitle,
                        style: ThemeTextStyles.labelSmall(context).copyWith(
                            color: AppColors.sunriseOnBackground
                                .withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Pantalla de una necesidad (Calmarme, Reírme…).
class NeedScreen extends StatelessWidget {
  final LunaNeed need;
  const NeedScreen({super.key, required this.need});

  @override
  Widget build(BuildContext context) {
    final meta = needMeta(need);
    final isGuest = !lunaAvailable();
    return BlocProvider(
      create: (_) => sl<RecommendationsCubit>(param1: need)..load(),
      child: Scaffold(
        appBar: AppBar(
            title: Text(meta.title),
            backgroundColor: Colors.transparent,
            elevation: 0),
        body: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
              AppSpacing.horizontalPaddingLg, 40),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: meta.color, borderRadius: BorderRadius.circular(26)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Kawaii(meta.illustration, size: 76),
                  Text(meta.title,
                      style: ThemeTextStyles.editorialHeadline(context,
                          fontSize: 26, color: AppColors.sunriseOnBackground)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Image.asset(kLunaImage, width: 28),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Elige lo que te apetezca. Antes y después te preguntaré cómo te sientes.',
                          style: ThemeTextStyles.bodySmall(context)
                              .copyWith(color: AppColors.sunriseOnBackground),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (isGuest)
              const LunaGateCard(
                  message:
                      'Crea tu cuenta para que Luna recuerde qué te funciona.')
            else
              LunaCard(
                child: BlocBuilder<RecommendationsCubit,
                    LunaLoad<List<ContentItemEntity>>>(
                  builder: (context, state) {
                    final cubit = context.read<RecommendationsCubit>();
                    return switch (state) {
                      LunaLoading() => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator())),
                      LunaFailed(:final message) =>
                        LunaErrorView(message: message, onRetry: cubit.load),
                      LunaLoaded(:final data) => Column(
                          children: [
                            for (final item in data)
                              GestureDetector(
                                onLongPress: () => showActivityOptions(
                                    context, item,
                                    onFeedback: cubit.sendFeedback),
                                child: LunaSuggestionRow(
                                  illustration: item.illustration,
                                  background: meta.color.withValues(alpha: 0.6),
                                  title: item.title,
                                  subtitle:
                                      '${item.durationMin} min · ${item.why}',
                                  badge: item.why
                                          .toLowerCase()
                                          .contains('te ayudó')
                                      ? const WorksBadge()
                                      : null,
                                  onTap: () => launchLunaActivity(
                                    context,
                                    item,
                                    userId: currentUserId(context),
                                    need: need,
                                    onFeedback: cubit.sendFeedback,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    };
                  },
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Mantén presionada una actividad para ver por qué Luna la sugiere o pedir que no te la recomiende.',
              textAlign: TextAlign.center,
              style: ThemeTextStyles.labelSmall(context)
                  .copyWith(color: context.extra.secondaryTextColor),
            ),
          ],
        ),
      ),
    );
  }
}
