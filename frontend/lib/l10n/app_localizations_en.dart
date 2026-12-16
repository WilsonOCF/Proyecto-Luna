// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Luna';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystem => 'System';

  @override
  String get responseScreenTitle => 'Luna\'s Response';

  @override
  String streakDaysWithLuna(int days) {
    return '$days days with Luna 🌸';
  }

  @override
  String homeGreetingMessage(String name, int streak) {
    return 'Good evening, $name 🌙 $streak days strong — that\'s something to be proud of.';
  }

  @override
  String homeGreetingNoEntries(String name) {
    return 'Hey $name, I\'m Luna. I\'m here whenever you\'re ready to talk 🌱';
  }

  @override
  String homeGreetingMorningStreak(String name, int streak) {
    return 'Good morning, $name! $streak-day streak — that\'s beautiful 🌸';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name ☀️ What\'s on your heart today?';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Hey $name 🌤️ How\'s your day going so far?';
  }

  @override
  String homeGreetingEveningNoStreak(String name) {
    return 'Good evening, $name 🌙 I\'m here if you want to talk.';
  }

  @override
  String homeGreetingLateNight(String name) {
    return 'Hey $name ⭐ Still up? I\'m listening.';
  }

  @override
  String get appTagline => 'a little light for you';

  @override
  String get onboardingSkip => 'Skip intro';

  @override
  String get onboardingTitle1 => 'A gentle space,\njust for you';

  @override
  String get onboardingSubtitle1 =>
      'Check in with how you\'re feeling —\nno pressure, just a quiet moment.';

  @override
  String get onboardingTitle2 => 'Meet Luna,\nyour companion';

  @override
  String get onboardingSubtitle2 =>
      'A friendly AI companion for\nreflection, not professional guidance.';

  @override
  String get onboardingTitle3 => 'Small steps,\nreal growth';

  @override
  String get onboardingSubtitle3 =>
      'Show up for yourself each day and\nwatch something beautiful grow.';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Luna\'s here whenever you are';

  @override
  String get loginCta => 'Talk to Luna';

  @override
  String get loginSignUpPrompt => 'Don\'t have an account? ';

  @override
  String get loginSignUpAction => 'Start growing';

  @override
  String get registerTitle => 'Start your journey';

  @override
  String get registerSubtitle => 'Luna is ready to listen';

  @override
  String get registerCta => 'Begin growing';

  @override
  String get registerSignInPrompt => 'Already have an account? ';

  @override
  String get registerSignInAction => 'Sign in';

  @override
  String get authContinueAsGuest => 'Continue as guest';

  @override
  String get guestWarningTitle => 'A quick heads-up';

  @override
  String get guestWarningMessage =>
      'As a guest, your entries aren\'t saved once you close the app. You can register anytime to keep them and your streak.';

  @override
  String get guestWarningRegisterInstead => 'Register instead';

  @override
  String get authLogOut => 'Log out';

  @override
  String get profileGuestLogInLabel => 'Log in';

  @override
  String get profileGuestRegisterLabel => 'Register';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authEmailHint => 'your@email.com';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => '••••••••';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authFullNameHint => 'Your name';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authOrDivider => 'or';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and Luna will send you a link to get back in.';

  @override
  String get forgotPasswordCta => 'Send reset link';

  @override
  String get forgotPasswordSuccessTitle => 'Check your email';

  @override
  String get forgotPasswordSuccessSubtitle =>
      'We sent a password reset link to your email. Follow it to set a new password.';

  @override
  String get forgotPasswordBackToLogin => 'Back to login';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authSignUpWithGoogle => 'Sign up with Google';

  @override
  String get passwordStrengthTooShort => 'Too short';

  @override
  String get passwordStrengthGettingThere => 'Getting there';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authConfirmPasswordHint => 'Re-enter your password';

  @override
  String get authConfirmPasswordMismatch => 'Passwords don\'t match';

  @override
  String get authFieldRequired => 'This field is required';

  @override
  String get ageConfirmationLabel => 'I\'m 18 or older';

  @override
  String get ageConfirmationError =>
      'Please confirm you\'re 18 or older to continue';

  @override
  String get ageConfirmationDialogTitle => 'One more thing';

  @override
  String get ageConfirmationDialogMessage =>
      'Please confirm you\'re 18 or older to use Luna.';

  @override
  String get ageConfirmationDialogConfirm => 'I\'m 18 or older';

  @override
  String get ageConfirmationDialogDecline => 'I\'m not 18';

  @override
  String get ageConfirmationDeclinedMessage =>
      'Your account has been removed since you can\'t confirm you\'re 18 or older.';

  @override
  String get authErrorUserNotFound => 'No account found with this email.';

  @override
  String get authErrorWrongPassword => 'Incorrect email or password.';

  @override
  String get authErrorEmailInUse =>
      'An account already exists with this email.';

  @override
  String get authErrorInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak. Use at least 6 characters.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authErrorNetworkFailed =>
      'No internet connection. Please check your network.';

  @override
  String get authErrorGeneric => 'Authentication failed. Please try again.';

  @override
  String get authErrorLoginFailed => 'Login failed. Please try again.';

  @override
  String get authErrorRegisterFailed =>
      'Registration failed. Please try again.';

  @override
  String get authErrorLogoutFailed => 'Logout failed. Please try again.';

  @override
  String get authErrorGoogleSyncFailed =>
      'Signed in with Google, but syncing your account failed. Please try again.';

  @override
  String get authErrorGoogleSignInFailed =>
      'Google sign-in failed. Please try again.';

  @override
  String get authErrorResetEmailFailed =>
      'Could not send reset email. Please try again.';

  @override
  String get authErrorSyncLanguageFailed =>
      'Failed to sync preferred language.';

  @override
  String get moodLabelHappy => 'Happy';

  @override
  String get moodLabelSad => 'Sad';

  @override
  String get moodLabelAngry => 'Angry';

  @override
  String get moodLabelAnxious => 'Uneasy';

  @override
  String get moodLabelCalm => 'Calm';

  @override
  String get moodLabelExcited => 'Excited';

  @override
  String get moodLabelGrateful => 'Grateful';

  @override
  String get moodLabelHopeful => 'Hopeful';

  @override
  String get moodLabelLonely => 'Lonely';

  @override
  String get moodLabelNeutral => 'Neutral';

  @override
  String get moodLabelScared => 'Scared';

  @override
  String get moodLabelBurnout => 'Drained';

  @override
  String get moodLabelContentPeaceful => 'Content & Peaceful';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonTalkToLuna => 'Talk to Luna';

  @override
  String get commonSavedToQuotesSnack => 'Saved to quotes 🌿';

  @override
  String get chatOfflineSnack =>
      'Looks like you\'re offline — try again when you\'re back 🌙';

  @override
  String get commonDismissBarrierLabel => 'Dismiss';

  @override
  String get lunaName => 'Luna';

  @override
  String get lunaAiSubtitle => 'AI Companion';

  @override
  String get navHomeLabel => 'Home';

  @override
  String get navJournalLabel => 'Journal';

  @override
  String get navProfileLabel => 'Profile';

  @override
  String get moodEntryDeleteAllTitle => 'Delete all entries?';

  @override
  String get moodEntryDeleteAllMessage =>
      'This deletes your journal entries and what Luna remembers from your chats. Your saved drawings, quotes and Sudoku history stay on this device.';

  @override
  String get moodEntryDeleteAllConfirm => 'Delete all';

  @override
  String get moodEntryDeleteAllFailedSnack =>
      'Couldn\'t delete your entries — try again.';

  @override
  String get homeMoodPromptLabel => 'How are you feeling today?';

  @override
  String get homeThoughtsLabelSad => 'What\'s weighing on you?';

  @override
  String get homeThoughtsLabelLonely => 'What\'s been on your mind?';

  @override
  String get homeThoughtsLabelAngry => 'What set this off?';

  @override
  String get homeThoughtsLabelWorried => 'What\'s worrying you?';

  @override
  String get homeThoughtsLabelBurnout => 'What\'s been draining you?';

  @override
  String get homeThoughtsLabelNeutralGood => 'What\'s going on today?';

  @override
  String get homeThoughtsLabelFeelGood => 'What\'s making you feel good?';

  @override
  String get homeThoughtsLabelGrateful => 'What are you grateful for?';

  @override
  String get homeThoughtsLabelHopeful => 'What are you looking forward to?';

  @override
  String get homeThoughtsLabelDefault => 'Tell me what\'s going on...';

  @override
  String get homeMoodRequiredSnack => 'Please select your mood first';

  @override
  String get homeThoughtsRequiredSnack => 'Please share your thoughts';

  @override
  String get homeThoughtsHint => 'What\'s on your mind today...';

  @override
  String get homeThoughtsEncouragementStart => 'What\'s on your mind... 🌱';

  @override
  String get homeThoughtsEncouragementContinue => 'Keep going...';

  @override
  String get homeThoughtsEncouragementOpeningUp => 'You\'re opening up 🌿';

  @override
  String get homeThoughtsEncouragementBeautiful => 'Beautiful reflection 🌸';

  @override
  String get homeThoughtsEncouragementListening => 'Luna is listening 💜';

  @override
  String get homeRecentEntriesLabel => 'Recent memories';

  @override
  String get homeSeeAllLabel => 'View full timeline';

  @override
  String get homeStreakMotivationStart =>
      'Small moments become meaningful habits.';

  @override
  String get homeStreakMotivationActive =>
      'You\'ve shown up for yourself every day.';

  @override
  String get homeStreakMotivationMilestone =>
      'One more day and your plant grows.';

  @override
  String homeDaysStreakChip(int streak) {
    return '$streak days streak';
  }

  @override
  String homeNextMilestoneHint(int days, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days to $milestone 🌱',
      one: '1 more day to $milestone 🌱',
    );
    return '$_temp0';
  }

  @override
  String get weeklyLetterBannerTitle => 'Your weekly letter';

  @override
  String get weeklyLetterScreenTitle => 'Weekly letter';

  @override
  String get weeklyLetterWaitingMessage =>
      'Keep journaling — your letter will be ready at the end of the week.';

  @override
  String get weeklyLetterErrorMessage =>
      'Your letter couldn\'t load. Check your connection and try again.';

  @override
  String get weeklyLetterRetry => 'Retry weekly letter';

  @override
  String get weeklyLetterShowLess => 'Show less';

  @override
  String get weeklyLetterReadMore => 'Read more';

  @override
  String weeklyLetterEntriesChip(int count) {
    return '$count entries';
  }

  @override
  String weeklyLetterStreakChip(int count) {
    return '🔥 $count day streak';
  }

  @override
  String journalDayStreakLabel(int count) {
    return '$count day streak';
  }

  @override
  String get journalSearchHint => 'Search entries...';

  @override
  String get journalCardOptionsColorLabel => 'card color';

  @override
  String get journalCardOptionsPinLabel => 'pin this entry';

  @override
  String get journalCardOptionsDeleteLabel => 'delete entry';

  @override
  String get journalCardOptionsDeleteTitle => 'Delete this entry?';

  @override
  String get journalCardOptionsDeleteMessage =>
      'This will remove it from your journal for good.';

  @override
  String get journalGridTitle => 'your journal';

  @override
  String get journalGridSubtitle => 'a little collection of your days';

  @override
  String get journalEmptyStateTitle => 'No journal yet';

  @override
  String get journalGridEmptyMessage =>
      'Every story begins with a single page.';

  @override
  String get journalActionFailedSnack =>
      'Couldn\'t save that change — try again.';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get timelineFilterAllMoods => 'All moods';

  @override
  String get timelineFilterAllMonths => 'All months';

  @override
  String get timelineNoResultsTitle => 'Nothing here yet';

  @override
  String get timelineNoResultsMessage =>
      'Try a different mood, month, or search word.';

  @override
  String get timelineReflection1 => '🌸 Spring brought many hopeful moments.';

  @override
  String get timelineReflection2 =>
      '🌙 You\'ve come a long way since these days.';

  @override
  String get timelineReflection3 =>
      '🍂 Your calmer days are becoming more frequent.';

  @override
  String get timelineReflection4 =>
      '☀️ Every entry here is a small act of showing up.';

  @override
  String get journalActivityBreathing => 'took a breather';

  @override
  String get journalActivityPuzzle => 'played a puzzle';

  @override
  String get journalActivityDrawing => 'made a little drawing';

  @override
  String get quotesScreenTitle => 'Saved quotes';

  @override
  String get quotesLoadingMessage => 'Loading saved quotes...';

  @override
  String get quotesEmptyTitle => 'No saved quotes yet';

  @override
  String get quotesEmptySubtitle =>
      'Quotes you save stay here, on this device.';

  @override
  String get quotesDeleteTitle => 'Delete quote?';

  @override
  String get quotesDeleteMessage => 'This will remove the saved quote.';

  @override
  String get quotesDeletedSnack => 'Quote deleted';

  @override
  String get quotesUndoAction => 'Undo';

  @override
  String get quotesLoadErrorMessage =>
      'Luna couldn\'t load your saved quotes just now.';

  @override
  String get responseTryAgainButton => 'Try again';

  @override
  String get responseGenericErrorMessage =>
      'Something went wrong on our end — let\'s try that again.';

  @override
  String get responseGuestBlockedTitle => 'Let\'s make this official';

  @override
  String get responseGuestBlockedMessage =>
      'I\'d love to talk this through with you, but that needs an account first — it only takes a moment, and I\'ll be right here.';

  @override
  String get responseGuestBlockedButton => 'Sign in to talk with Luna';

  @override
  String get responseShareButton => 'Share';

  @override
  String get responseDoneLabel => 'Done';

  @override
  String get responseKeepChattingLabel => 'Keep chatting';

  @override
  String get responseMoodTagExpressing => 'Expressing';

  @override
  String get responseMoodTagReflecting => 'Reflecting';

  @override
  String get responseMoodTagGrowing => 'Growing';

  @override
  String get responseThinkingLabel => 'Luna is thinking';

  @override
  String get responseShareCardHeading => 'Luna says';

  @override
  String get responseYourMoodLabel => 'YOUR MOOD';

  @override
  String get responseLunaSaysLabel => 'LUNA SAYS';

  @override
  String get responseSaveQuoteTooltip => 'Save quote';

  @override
  String get responseCopiedToClipboardSnack => 'Copied to clipboard 🌿';

  @override
  String get lunaSubtitle => 'Your journaling companion';

  @override
  String get afterFeelingPromptLabel => 'How are you feeling after this?';

  @override
  String get afterFeelingCalmLabel => 'Calm';

  @override
  String get afterFeelingCalmMessage => 'Thanks for checking in with yourself.';

  @override
  String get afterFeelingLovedLabel => 'Loved';

  @override
  String get afterFeelingLovedMessage =>
      'You deserve every bit of that love. Hold onto it.';

  @override
  String get afterFeelingBetterLabel => 'Better';

  @override
  String get afterFeelingBetterMessage =>
      'Thanks for taking a moment to reflect.';

  @override
  String get afterFeelingStillSadLabel => 'Still sad';

  @override
  String get afterFeelingStillSadMessage =>
      'It\'s okay to still feel this way. Take your time, and reach out to someone you trust if you want support.';

  @override
  String afterFeelingYouAreFeeling(String label) {
    return 'You are feeling $label';
  }

  @override
  String get afterFeelingTakeYourTime => 'Take your time';

  @override
  String get afterFeelingTalkToLunaAgain => 'Talk to Luna again';

  @override
  String get afterFeelingThankYouLuna => 'Thank you, Luna';

  @override
  String get afterFeelingImOkay => 'I\'ll be okay';

  @override
  String get moodChoicePrompt => 'what would feel good right now?';

  @override
  String get moodChoiceSubPrompt => 'whatever feels right right now';

  @override
  String get moodChoiceTalkSubtitle => 'share what\'s on your mind';

  @override
  String get moodChoiceBreatheTitle => 'Breathe with Luna';

  @override
  String get moodChoiceBreatheSubtitle => 'a slow, guided breath';

  @override
  String get moodChoiceDrawTitle => 'Free Draw';

  @override
  String get moodChoiceDrawSubtitle => 'no pressure, just color';

  @override
  String get moodChoiceSudokuTitle => 'Sudoku';

  @override
  String get moodChoiceSudokuSubtitle => 'a small, calm puzzle';

  @override
  String get chatInputHint => 'Share what\'s on your mind...';

  @override
  String get chatEmptyStateMessage =>
      'Hi, I\'m Luna 💜\nTell me how you\'re feeling.';

  @override
  String get chatTypingLabel => 'Luna is typing';

  @override
  String get chatSessionEndGladMessage =>
      'Glad you took a moment for yourself 💜';

  @override
  String get chatSessionEndSavedMessage =>
      'This session has been saved to your journal.';

  @override
  String get chatBackToHomeButton => 'Back to Home';

  @override
  String get chatReportTitle => 'What\'s wrong with this response?';

  @override
  String get chatReportReasonOffensive => 'Offensive or harmful';

  @override
  String get chatReportReasonInaccurate => 'Inaccurate or unhelpful';

  @override
  String get chatReportReasonUncomfortable => 'Made me uncomfortable';

  @override
  String get chatReportReasonOther => 'Other';

  @override
  String get chatReportCommentHint =>
      'Anything else you want us to know? (optional)';

  @override
  String get chatReportSubmitButton => 'Submit report';

  @override
  String get chatReportSuccessSnack => 'Thanks, your report was sent.';

  @override
  String get chatReportErrorSnack => 'Something went wrong — please try again.';

  @override
  String get sudokuHowToPlayTitle => 'How to play';

  @override
  String get sudokuHowToPlayMessage =>
      'Fill every row, column, and 3x3 box with the digits 1-9, no repeats. Switch to Candidate mode to pencil in notes, and turn on Auto Candidate Mode so the game clears out notes for you as you go.';

  @override
  String get sudokuGotIt => 'Got it';

  @override
  String get sudokuNewGameMenuItem => 'New game';

  @override
  String get sudokuDifficultyEasy => 'Easy';

  @override
  String sudokuMistakesLabel(int mistakes, int max) {
    return 'Mistakes: $mistakes/$max';
  }

  @override
  String get sudokuPausedLabel => 'paused';

  @override
  String get sudokuDoneButton => 'done';

  @override
  String get sudokuOutcomeSuccessMessage => 'You did it! 🌟';

  @override
  String get sudokuOutcomeFailMessage =>
      'No worries, some puzzles are tricky 🌱';

  @override
  String get sudokuResultSaveFailedNotice =>
      'Couldn\'t save this round to your history — no biggie, keep playing!';

  @override
  String get sudokuGenerationFailedMessage =>
      'Couldn\'t put together a puzzle just now.';

  @override
  String get sudokuOutcomeNewGameButton => 'New Game';

  @override
  String get sudokuOutcomeBackButton => 'Back';

  @override
  String get sudokuAutoCandidateModeLabel => 'Auto Candidate Mode';

  @override
  String get sudokuNormalModeLabel => 'Normal';

  @override
  String get sudokuCandidateModeLabel => 'Candidate';

  @override
  String get drawTopBarTitle => 'free draw';

  @override
  String get drawUndoButton => 'undo';

  @override
  String get drawClearButton => 'clear';

  @override
  String get drawSavedSnack => 'Drawing saved to your profile';

  @override
  String get drawSaveErrorSnack =>
      'Couldn\'t save your drawing — try again in a moment.';

  @override
  String get drawTalkToLunaLink => 'feel like talking to luna now?';

  @override
  String get drawViewerTitle => 'your drawing';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileSubtitle => 'Luna friend';

  @override
  String get profileGuestSubtitle => 'Just visiting as a guest';

  @override
  String get profileFallbackName => 'Friend';

  @override
  String get profileQuotesEmptySubtitle =>
      'Quotes you save stay here, on this device.';

  @override
  String get profileSettingsSectionLabel => 'SETTINGS';

  @override
  String get profileSettingsAppearance => 'Appearance';

  @override
  String get profileSettingsLanguage => 'Language';

  @override
  String get languageChangeFailedSnack =>
      'Couldn\'t change language — try again.';

  @override
  String get profileJournalDataSectionLabel => 'JOURNAL DATA';

  @override
  String get profileDeleteAllEntriesLabel => 'Delete all journal entries';

  @override
  String get profileAccountSectionLabel => 'ACCOUNT';

  @override
  String get profileDeleteAccountLabel => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account permanently?';

  @override
  String get accountDeleteMessage =>
      'This permanently deletes your account and everything tied to it — journal entries, saved quotes, drawings, and sudoku history — from our servers and this device. This cannot be undone, and it\'s different from deleting your journal entries only.';

  @override
  String get accountDeleteConfirm => 'Delete account';

  @override
  String get accountDeleteFailedSnack =>
      'Couldn\'t delete your account — try again.';

  @override
  String get profileDrawingsTitle => 'My Drawings';

  @override
  String get profileDrawingsErrorSubtitle =>
      'Couldn\'t load your drawings just now — check back in a bit.';

  @override
  String get profileDrawingsEmptySubtitle => 'Your creativity has a home here.';

  @override
  String get profileDrawingDeletedSnack => 'Drawing deleted';

  @override
  String get profileSudokuHistoryTitle => 'Sudoku History';

  @override
  String get profileSudokuHistoryErrorSubtitle =>
      'Couldn\'t load your Sudoku history just now — check back in a bit.';

  @override
  String get profileSudokuHistoryEmptySubtitle =>
      'Play a round of Sudoku to see your results here';

  @override
  String get profileSudokuResultDeletedSnack => 'Result deleted';

  @override
  String get profileSudokuRelativeToday => 'Today';

  @override
  String get profileSudokuRelativeYesterday => 'Yesterday';

  @override
  String get profileSudokuSolvedIt => 'Solved it';

  @override
  String get profileSudokuGaveItAGo => 'Gave it a go';

  @override
  String profileSudokuRelativeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String profileSudokuMistakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
    );
    return '$_temp0';
  }

  @override
  String get breathingHeaderLabel => 'Breathe with Luna';

  @override
  String get breathingPhaseIn => 'Breathe in';

  @override
  String get breathingPhaseOut => 'Breathe out';

  @override
  String breathingPhaseSecondsRemaining(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get breathingConfigErrorMessage =>
      'Couldn\'t load the breathing exercise — let\'s try again.';

  @override
  String get affirmationHeader => 'A word from Luna 💙';

  @override
  String get affirmationSubheader => 'A personalized card just for you';

  @override
  String get affirmationSignature => '— Luna 🌿';

  @override
  String get affirmationNextCardButton => 'Next card ↻';

  @override
  String get affirmationPrimaryStartBreathing => 'Start breathing';

  @override
  String get affirmationPrimaryStartDrawing => 'Start drawing';

  @override
  String get affirmationPrimaryPlaySudoku => 'Play Sudoku';

  @override
  String get lunaCheckInTitle => 'Feel a little lighter?';

  @override
  String get lunaCheckInSubtitle => 'I\'m here if you want to talk more.';

  @override
  String get lunaCheckInDismiss => 'I\'m good for now';

  @override
  String get streakCelebrationKeepGoingButton => 'keep going';

  @override
  String get chatSendFailedMessages0 =>
      'Luna can\'t reply right now. Try again in a minute?';

  @override
  String get chatSendFailedMessages1 =>
      'Something got in the way and Luna couldn\'t reply. Another go in a minute might work 🌙';

  @override
  String get chatSendFailedMessages2 =>
      'That message didn\'t go through. Try sending it again in a minute?';

  @override
  String get chatSendFailedMessages3 =>
      'Luna\'s having trouble replying at the moment. Try again shortly.';

  @override
  String get chatSendFailedMessages4 =>
      'Couldn\'t get a reply just now. Give it a moment and try again 💜';

  @override
  String get streakCelebrationAffirmations0 =>
      'A whole week of showing up for yourself. Luna noticed 🌸';

  @override
  String get streakCelebrationAffirmations1 =>
      'Seven days of choosing yourself, one thought at a time.';

  @override
  String get streakCelebrationAffirmations2 =>
      'You kept coming back — that\'s the whole secret, really.';

  @override
  String get streakCelebrationAffirmations3 =>
      'Luna is so glad you\'re still here, day after day.';

  @override
  String get streakCelebrationAffirmations4 =>
      'This is what taking care of you looks like. Keep it up.';

  @override
  String get streakCelebrationAffirmations5 =>
      'A full week, gently and honestly. That\'s worth celebrating.';

  @override
  String streakCelebrationNextMilestone(int days) {
    return '$days days until your next milestone';
  }

  @override
  String get streakCelebrationAllMilestonesReached =>
      'You\'ve reached every milestone — amazing!';

  @override
  String get streakCelebrationEyebrowLabel => 'Streak days';

  @override
  String get streakCelebrationProgressSemanticLabel =>
      'Progress toward your next milestone';

  @override
  String get streakGrowthStageSeedLabel => 'Seed 🌱';

  @override
  String get streakGrowthStageSproutLabel => 'Sprout 🌿';

  @override
  String get streakGrowthStagePlantLabel => 'Growing 🪴';

  @override
  String get streakGrowthStageBlossomLabel => 'Blossom 🌺';

  @override
  String get streakGrowthStageBloomingLabel => 'Blooming 🌸';

  @override
  String get authSuccessTitle => 'You\'re in!';

  @override
  String get authSuccessMessage => 'Luna\'s glad you\'re here.';

  @override
  String get startupErrorMessage =>
      'Hmm, something interrupted us while getting things ready.';

  @override
  String get startupErrorSubtext => 'Give it another try in a moment.';

  @override
  String get startupErrorRetry => 'Try again';
}
