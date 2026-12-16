import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/models/mood_type.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/home/domain/entities/mood_entry_entity.dart';
import 'package:lueur/features/home/presentation/cubit/mood_cubit.dart';
import 'package:lueur/features/home/presentation/cubit/mood_state.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_profile_widgets.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:lueur/features/plant/presentation/cubit/plant_cubit.dart';
import 'package:lueur/features/plant/presentation/cubit/plant_state.dart';

/// Diario de Luna 2.0 (como en el mockup): racha, entradas, momentos de
/// Luna, lo que te funciona, esta semana y la carta semanal.
class LunaJournalScreen extends StatelessWidget {
  const LunaJournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = !lunaAvailable();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<MoodCubit>()),
        BlocProvider(create: (_) => sl<PlantCubit>()..loadPlant()),
        BlocProvider(
          create: (_) {
            final c = sl<LunaSettingsCubit>();
            if (!isGuest) c.load();
            return c;
          },
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<MoodCubit, MoodState>(
          builder: (context, moodState) {
            final entries = moodState is MoodHistorySuccess
                ? moodState.entries
                : const <MoodEntryEntity>[];
            final weekAgo = DateTime.now().subtract(const Duration(days: 7));
            final thisWeek = entries
                .where((e) => e.createdAt.isAfter(weekAgo))
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.horizontalPaddingLg,
                0,
                AppSpacing.horizontalPaddingLg,
                lunaBottomInset(context),
              ),
              children: [
                LunaScreenTitle(
                  'Diario',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Vista en cuadrícula',
                        icon: Icon(Icons.grid_view_rounded,
                            color: context.extra.primaryColor),
                        onPressed: () => context.push(AppRoutes.journalGrid),
                      ),
                      const ProfileAvatarButton(),
                    ],
                  ),
                ),
                _Stats(entriesCount: entries.length, isGuest: isGuest),
                if (!isGuest) const WhatWorksCard(),
                LunaSectionTitle(
                  'Esta semana',
                  action: 'Ver todo',
                  onAction: () => context.push(AppRoutes.timeline),
                ),
                if (moodState is MoodLoading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (thisWeek.isEmpty)
                  LunaCard(
                    child: Column(
                      children: [
                        Image.asset(kLunaImage, width: 70),
                        const SizedBox(height: 6),
                        Text(
                          'Esta semana aún no hay entradas. Cuéntale a Luna cómo estás 💜',
                          textAlign: TextAlign.center,
                          style: ThemeTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                  )
                else
                  for (final e in thisWeek.take(12)) _EntryCard(entry: e),
                const SizedBox(height: 12),
                LunaCard(
                  onTap: () => context.push(AppRoutes.weeklyLetter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LunaTag('Carta semanal', icon: Icons.mail_rounded),
                      const SizedBox(height: 8),
                      Text(
                        'Luna te escribe una carta con lo bonito de tu semana. Léela cuando quieras.',
                        style: ThemeTextStyles.bodyMedium(context),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  final int entriesCount;
  final bool isGuest;
  const _Stats({required this.entriesCount, required this.isGuest});

  @override
  Widget build(BuildContext context) {
    final streak = context.select<PlantCubit, int>(
      (c) => c.state is PlantLoaded ? (c.state as PlantLoaded).streakDays : 0,
    );
    final memories = context.select<LunaSettingsCubit, int>(
      (c) => c.state is LunaLoaded<LunaProfileEntity>
          ? (c.state as LunaLoaded<LunaProfileEntity>).data.memoriesCount
          : 0,
    );
    return Row(
      children: [
        _StatTile(value: '$streak', label: 'días de racha'),
        const SizedBox(width: 10),
        _StatTile(value: '$entriesCount', label: 'entradas'),
        if (!isGuest) ...[
          const SizedBox(width: 10),
          _StatTile(
            value: '$memories',
            label: 'momentos de Luna',
            onTap: () => context.push(AppRoutes.lunaMemory),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;
  const _StatTile({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: LunaCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Text(
                value,
                style: ThemeTextStyles.headlineSmall(context).copyWith(
                    color: context.extra.primaryColor,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: ThemeTextStyles.labelSmall(context)
                    .copyWith(color: context.extra.secondaryTextColor),
              ),
            ],
          ),
        ),
      );
}

class _EntryCard extends StatelessWidget {
  final MoodEntryEntity entry;
  const _EntryCard({required this.entry});

  static const _activityTitles = {
    'breathing': ('Respiraste con Luna', 'calm'),
    'sudoku': ('Jugaste sudoku', 'puzzle'),
    'drawing': ('Dibujaste un rato', 'letter'),
    'letter_read': ('Leíste tu carta semanal', 'letter'),
  };

  String _when(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    final time = DateFormat('h:mm a', 'es').format(d);
    if (diff == 0) return 'Hoy · $time';
    if (diff == 1) return 'Ayer · $time';
    final name = DateFormat('EEEE', 'es').format(d);
    return '${name[0].toUpperCase()}${name.substring(1)} · $time';
  }

  @override
  Widget build(BuildContext context) {
    final activity = _activityTitles[entry.entryType];
    final mood = moodTypeFromEmoji(entry.emoji);
    final thoughts = entry.thoughts.trim();
    final title = activity?.$1 ??
        (thoughts.isEmpty
            ? 'Hablaste con Luna'
            : (thoughts.length > 60
                ? '${thoughts.substring(0, 60)}…'
                : thoughts));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LunaCard(
        onTap: () => context.push(AppRoutes.timeline, extra: entry.createdAt),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              height: 46,
              child: activity != null
                  ? Kawaii(activity.$2, size: 44)
                  : Image.asset((mood ?? MoodType.neutral).assetPath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTextStyles.titleSmall(context)),
                  Text(
                    _when(entry.createdAt),
                    style: ThemeTextStyles.labelSmall(context)
                        .copyWith(color: context.extra.secondaryTextColor),
                  ),
                ],
              ),
            ),
            if (entry.aiResponse.isNotEmpty)
              const Icon(Icons.chat_bubble_rounded,
                  size: 16, color: AppColors.lavenderLilac),
          ],
        ),
      ),
    );
  }
}
