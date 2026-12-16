import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/notifications/reminder_service.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/screens/activities_screen.dart';
import 'package:lueur/features/luna/presentation/screens/plans_screens.dart';
import 'package:lueur/features/luna/presentation/widgets/activity_launcher.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

/// Bloque de Luna en Inicio: vínculo, "Luna se acordó" y sugerencias.
/// Necesita un [LunaHomeCubit] arriba en el árbol.
class LunaHomeSection extends StatefulWidget {
  /// true: vínculo y seguimientos (arriba). false: sugerencias (abajo).
  final bool top;
  const LunaHomeSection({super.key, this.top = true});

  @override
  State<LunaHomeSection> createState() => _LunaHomeSectionState();
}

class _LunaHomeSectionState extends State<LunaHomeSection> {
  bool _onboardingShown = false;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (!widget.top) return;
    // Al tocar el aviso de un plan nuevo, abrir ese plan.
    final router = GoRouter.of(context);
    sl<ReminderService>().onTap = (payload) {
      final id = int.tryParse(payload.replaceFirst('plan:', ''));
      if (payload.startsWith('plan:') && id != null) {
        router.push(AppRoutes.planDetail, extra: id);
      }
    };
    // Al volver a la app, revisar si hay planes nuevos para ti.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted) context.read<LunaHomeCubit>().checkNewPlans();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  void _maybeOnboard(LunaLoad<LunaHomeData> state) {
    if (_onboardingShown ||
        state is! LunaLoaded<LunaHomeData> ||
        state.data.profile.onboardingDone) return;
    _onboardingShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.push(AppRoutes.lunaOnboarding);
      if (mounted) context.read<LunaHomeCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LunaHomeCubit, LunaLoad<LunaHomeData>>(
      listener: (context, state) {
        if (widget.top) _maybeOnboard(state);
      },
      builder: (context, state) {
        if (state is! LunaLoaded<LunaHomeData>) return const SizedBox.shrink();
        final data = state.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.top) ...[
              _BondBar(profile: data.profile),
              for (final f in data.followUps) _FollowUpCard(followUp: f),
            ],
            if (!widget.top && data.suggestions.isNotEmpty) ...[
              LunaSectionTitle('Luna te sugiere',
                  action: 'Ver actividades',
                  onAction: () => context.go(AppRoutes.activities)),
              LunaCard(
                child: Column(
                  children: [
                    for (final item in data.suggestions)
                      LunaSuggestionRow(
                        illustration: item.illustration,
                        background: AppColors.lunaTilePeach,
                        title: item.title,
                        subtitle: '${item.durationMin} min · ${item.why}',
                        onTap: () => launchLunaActivity(
                          context,
                          item,
                          userId: currentUserId(context),
                          onFeedback: (_) async =>
                              context.read<LunaHomeCubit>().load(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (!widget.top && data.planForYou != null) ...[
              LunaSectionTitle(
                'Un plan para ti',
                action: 'Ver todos',
                onAction: () => context.go(AppRoutes.plans),
              ),
              _PlanForYouCard(plan: data.planForYou!),
            ],
          ],
        );
      },
    );
  }
}

class _PlanForYouCard extends StatelessWidget {
  final PlanEntity plan;
  const _PlanForYouCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final meta = planKindMeta(plan.kind);
    return LunaCard(
      onTap: () => context.push(AppRoutes.planDetail, extra: plan.id),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: meta.color,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Kawaii(meta.illustration, size: 46),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.title, style: ThemeTextStyles.titleMedium(context)),
                Text(
                  '${formatPlanDate(plan.startsAt)} · ${plan.membersCount} van',
                  style: ThemeTextStyles.bodySmall(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: AppColors.lunaOk,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Organiza ${plan.ownerName} · lugar público',
                      style: ThemeTextStyles.labelSmall(context).copyWith(
                        color: AppColors.lunaOk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BondBar extends StatelessWidget {
  final LunaProfileEntity profile;
  const _BondBar({required this.profile});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: Row(
          children: [
            const Icon(Icons.favorite_rounded,
                size: 16, color: AppColors.lavenderLilac),
            const SizedBox(width: 6),
            Text(
              'Vínculo nivel ${profile.bondLevel}',
              style: ThemeTextStyles.labelMedium(context).copyWith(
                  color: context.extra.secondaryTextColor,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value:
                      profile.bondProgress == 0 ? 0.04 : profile.bondProgress,
                  minHeight: 8,
                  backgroundColor:
                      (context.extra.primaryColor ?? AppColors.primary)
                          .withValues(alpha: 0.13),
                  color: context.extra.primaryColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${profile.memoriesCount} recuerdos',
              style: ThemeTextStyles.labelSmall(context)
                  .copyWith(color: context.extra.secondaryTextColor),
            ),
          ],
        ),
      );
}

class _FollowUpCard extends StatelessWidget {
  final FollowUpEntity followUp;
  const _FollowUpCard({required this.followUp});

  Future<void> _answer(BuildContext context, int mood, String label) async {
    final cubit = context.read<LunaHomeCubit>();
    await cubit.answerFollowUp(followUp.id, mood, label);
    if (!context.mounted) return;
    context.push(
      AppRoutes.chat,
      extra: {
        'userId': currentUserId(context),
        'thoughts': '${followUp.question} $label',
      },
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: LunaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const LunaTag('Luna se acordó'),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context
                        .read<LunaHomeCubit>()
                        .dismissFollowUp(followUp.id),
                    child: Icon(Icons.close_rounded,
                        size: 18, color: context.extra.secondaryTextColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(followUp.question,
                  style: ThemeTextStyles.titleMedium(context)),
              if (followUp.memoryText.isNotEmpty)
                Text(
                  'Me contaste: ${followUp.memoryText.toLowerCase()}',
                  style: ThemeTextStyles.bodySmall(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final (face, label, mood) in [
                    ('happy', 'Bien', 5),
                    ('neutral', 'Regular', 3),
                    ('sad', 'Mal', 1)
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: OutlinedButton(
                          onPressed: () => _answer(
                              context,
                              mood,
                              label == 'Bien'
                                  ? 'Me fue bien'
                                  : label == 'Mal'
                                      ? 'Me fue mal'
                                      : 'Más o menos'),
                          style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8)),
                          child: Column(
                            children: [
                              Image.asset('assets/illustrations/$face.png',
                                  width: 28, height: 28),
                              Text(label,
                                  style: ThemeTextStyles.labelSmall(context)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}
