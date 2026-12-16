import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:lueur/core/constants/app_sizes.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/home/domain/entities/mood_entry_entity.dart';
import 'package:lueur/features/plant/domain/entities/plant_stage.dart';
import 'package:lueur/features/plant/domain/entities/streak_milestone.dart';
import 'package:lueur/l10n/app_localizations.dart';

/// Journal reflection card — current streak, a 7-day activity graph, the
/// growing plant, and a motivational line. Visualizes only; never recomputes.
class StreakCardWidget extends StatelessWidget {
  static const double _minBarHeight = 12;
  static const double _maxBarHeight = 44;

  // `DateFormat('E', locale)` requires locale data initialized via
  // `initializeDateFormatting()` for locales outside the default set.
  static String _dayLabel(BuildContext context, DateTime day) {
    final locale = Localizations.localeOf(context);
    return DateFormat('E', locale.toString()).format(day).substring(0, 1);
  }

  static String _motivationalMessage(BuildContext context, int streakDays) {
    final l10n = AppLocalizations.of(context)!;
    if (streakDays <= 0) return l10n.homeStreakMotivationStart;
    final next = StreakMilestone.next(streakDays);
    if (next != null && next.days - streakDays == 1) {
      return l10n.homeStreakMotivationMilestone;
    }
    return l10n.homeStreakMotivationActive;
  }

  final List<MoodEntryEntity> entries;
  final int streakDays;

  const StreakCardWidget({
    super.key,
    required this.entries,
    required this.streakDays,
  });

  Map<DateTime, int> _countsByDay() {
    final counts = <DateTime, int>{};
    for (final entry in entries) {
      final localCreatedAt = entry.createdAt.toLocal();
      final day = DateTime(
        localCreatedAt.year,
        localCreatedAt.month,
        localCreatedAt.day,
      );
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final extra = context.extra;
    final counts = _countsByDay();
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final days = List.generate(
      7,
      (i) => todayDate.subtract(Duration(days: 6 - i)),
    );
    final maxCount = counts.values.isEmpty
        ? 1
        : counts.values.reduce((a, b) => a > b ? a : b);

    return Semantics(
      container: true,
      label: AppLocalizations.of(context)!.journalDayStreakLabel(streakDays),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.spaceLg),
        decoration: BoxDecoration(
          color: extra.cardBackgroundColor,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
          boxShadow: [
            BoxShadow(
              color: (extra.shadowColor ?? AppColors.overlayBlack)
                  .withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!
                        .journalDayStreakLabel(streakDays),
                    overflow: TextOverflow.ellipsis,
                    style: ThemeTextStyles.titleMedium(context),
                  ),
                ),
                // Same growth-stage plant as the greeting card, grown from
                // the same streak count, so it stays in sync with the label above.
                Lottie.asset(
                  PlantStage.fromStreak(streakDays).lottiePath,
                  width: AppSizes.avatarSm,
                  height: AppSizes.avatarSm,
                  fit: BoxFit.contain,
                  repeat: true,
                  errorBuilder: (_, __, ___) => SizedBox(
                    width: AppSizes.avatarSm,
                    height: AppSizes.avatarSm,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.spaceMd),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final isToday = day == todayDate;
                final count = counts[day] ?? 0;
                final ratio = count / maxCount;
                final height =
                    _minBarHeight + ratio * (_maxBarHeight - _minBarHeight);
                final barColor = count > 0
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.15);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 16.h,
                      child: isToday
                          ? Text('🌱', style: TextStyle(fontSize: 14.sp))
                          : null,
                    ),
                    SizedBox(height: AppSpacing.spaceXs),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 16.w,
                      height: height,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _dayLabel(context, day),
                      style: ThemeTextStyles.captionSmall(context),
                    ),
                  ],
                );
              }).toList(),
            ),
            SizedBox(height: AppSpacing.spaceMd),
            Text(
              _motivationalMessage(context, streakDays),
              style: ThemeTextStyles.bodySmall(context).copyWith(
                color: extra.secondaryTextColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
