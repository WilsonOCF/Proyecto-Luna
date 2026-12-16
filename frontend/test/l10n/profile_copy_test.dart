import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lueur/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final es = lookupAppLocalizations(const Locale('es'));

  group('Profile error subtitles', () {
    test('no longer promise a pull-to-refresh gesture', () {
      for (final text in [
        en.profileDrawingsErrorSubtitle,
        en.profileSudokuHistoryErrorSubtitle,
        es.profileDrawingsErrorSubtitle,
        es.profileSudokuHistoryErrorSubtitle,
      ]) {
        expect(text.toLowerCase(), isNot(contains('pull')));
        expect(text.toLowerCase(), isNot(contains('desliza')));
      }
    });
  });

  group('Delete-all confirmation', () {
    test('says drawings, quotes and Sudoku history stay', () {
      expect(
        en.moodEntryDeleteAllMessage,
        allOf(
          contains('drawings'),
          contains('quotes'),
          contains('Sudoku history stay'),
        ),
      );
      expect(
        es.moodEntryDeleteAllMessage,
        allOf(
          contains('dibujos'),
          contains('citas'),
          contains('este dispositivo'),
        ),
      );
    });
  });

  group('Saved quotes empty state', () {
    test('only promises device storage', () {
      for (final text in [en.quotesEmptySubtitle, en.profileQuotesEmptySubtitle]) {
        expect(text, contains('on this device'));
        expect(text.toLowerCase(), isNot(contains('remember')));
      }
      for (final text in [es.quotesEmptySubtitle, es.profileQuotesEmptySubtitle]) {
        expect(text, contains('este dispositivo'));
        expect(text.toLowerCase(), isNot(contains('recuerda')));
      }
    });
  });

  group('Spanish plurals', () {
    test('days ago uses the right form per count', () {
      expect(es.profileSudokuRelativeDaysAgo(1), 'hace 1 día');
      expect(es.profileSudokuRelativeDaysAgo(2), 'hace 2 días');
    });

    test('mistakes uses the right form per count', () {
      expect(es.profileSudokuMistakesCount(1), '1 error');
      expect(es.profileSudokuMistakesCount(3), '3 errores');
    });
  });
}
