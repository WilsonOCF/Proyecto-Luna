import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lueur/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final es = lookupAppLocalizations(const Locale('es'));

  group('Chat send-failure messages', () {
    test('are honest: nothing pretends Luna is a person with a phone', () {
      final all = [
        en.chatSendFailedMessages0,
        en.chatSendFailedMessages1,
        en.chatSendFailedMessages2,
        en.chatSendFailedMessages3,
        en.chatSendFailedMessages4,
      ];
      for (final text in all) {
        expect(text.toLowerCase(), isNot(contains('signal')));
        expect(text.toLowerCase(), isNot(contains('glitch')));
        expect(text.toLowerCase(), isNot(matches(RegExp(r'\bugh\b'))));
        expect(text.toLowerCase(), isNot(contains('catch that')));
        expect(text, isNotEmpty);
      }
      expect(en.chatSendFailedMessages0, contains("Luna can't reply right now"));
    });

    test('Spanish versions exist and stay honest', () {
      final all = [
        es.chatSendFailedMessages0,
        es.chatSendFailedMessages1,
        es.chatSendFailedMessages2,
        es.chatSendFailedMessages3,
        es.chatSendFailedMessages4,
      ];
      for (final text in all) {
        expect(text, isNotEmpty);
        expect(text.toLowerCase(), isNot(contains('señal')));
      }
    });
  });

  group('Tone: no human feelings or promises the app cannot keep', () {
    test('report confirmation does not promise a follow-up', () {
      expect(en.chatReportSuccessSnack, 'Thanks, your report was sent.');
      expect(es.chatReportSuccessSnack, contains('reporte'));
    });

    test('Luna does not claim to miss, be proud of, or be in awe of anyone',
        () {
      expect(en.loginSubtitle.toLowerCase(), isNot(contains('missed')));
      expect(
        en.homeGreetingMessage('Alex', 3),
        isNot(contains('proud of you')),
      );
      expect(en.streakCelebrationAllMilestonesReached, isNot(contains('awe')));
      expect(es.loginSubtitle.toLowerCase(), isNot(contains('extrañ')));
      expect(
        es.homeGreetingMessage('Alex', 3).toLowerCase(),
        isNot(contains('orgullosa de ti')),
      );
    });

    test('the Sudoku help does not say Luna does the work', () {
      expect(en.sudokuHowToPlayMessage, isNot(contains('Luna clear')));
      expect(es.sudokuHowToPlayMessage, isNot(contains('Luna limpia')));
    });

    test('the delete-all warning still says what Luna remembers is deleted',
        () {
      expect(en.moodEntryDeleteAllMessage, contains('what Luna remembers'));
      expect(es.moodEntryDeleteAllMessage, contains('Luna recuerda'));
    });
  });
}
