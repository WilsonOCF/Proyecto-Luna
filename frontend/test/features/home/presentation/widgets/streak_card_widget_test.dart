import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lueur/core/styling/app_theme.dart';
import 'package:lueur/features/home/presentation/widgets/streak_card_widget.dart';
import 'package:lueur/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    await Future.wait([
      initializeDateFormatting('es'),
      initializeDateFormatting('en'),
    ]);
  });

  Widget buildApp({required Locale locale}) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, child) => MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StreakCardWidget(entries: [], streakDays: 3),
        ),
      ),
    );
  }

  testWidgets('renders English weekday initials when locale is English',
      (tester) async {
    await tester.pumpWidget(buildApp(locale: const Locale('en')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Today's initial should always be present in the 7-day strip.
    final today = DateFormatFallback.englishInitial(DateTime.now());
    expect(find.text(today), findsWidgets);
  });

  testWidgets('renders Spanish weekday initials when locale is Spanish',
      (tester) async {
    await tester.pumpWidget(buildApp(locale: const Locale('es')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final today = DateFormatFallback.spanishInitial(DateTime.now());
    expect(find.text(today), findsWidgets);
  });

  testWidgets('renders a motivational message', (tester) async {
    await tester.pumpWidget(buildApp(locale: const Locale('es')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    expect(find.text(l10n.homeStreakMotivationActive), findsOneWidget);
  });
}

/// Mirrors the widget's English fallback path (`DateFormat('E')`'s first
/// character) so the test can assert against today's label without
/// duplicating the widget's day-generation logic.
class DateFormatFallback {
  static String englishInitial(DateTime day) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[day.weekday - 1][0];
  }

  static String spanishInitial(DateTime day) {
    const names = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    return names[day.weekday - 1][0];
  }
}
