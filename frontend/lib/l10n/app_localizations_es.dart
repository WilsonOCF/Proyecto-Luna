// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Luna';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Oscuro';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get responseScreenTitle => 'Respuesta de Luna';

  @override
  String streakDaysWithLuna(int days) {
    return '$days días con Luna 🌸';
  }

  @override
  String homeGreetingMessage(String name, int streak) {
    return 'Buenas noches, $name 🌙 $streak días seguidos — eso es algo de lo que estar orgulloso.';
  }

  @override
  String homeGreetingNoEntries(String name) {
    return 'Hola $name, soy Luna. Estoy aquí cuando quieras hablar 🌱';
  }

  @override
  String homeGreetingMorningStreak(String name, int streak) {
    return '¡Buenos días, $name! Racha de $streak días — qué bonito 🌸';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Buenos días, $name ☀️ ¿Qué sientes hoy?';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Hola $name 🌤️ ¿Cómo va tu día?';
  }

  @override
  String homeGreetingEveningNoStreak(String name) {
    return 'Buenas noches, $name 🌙 Estoy aquí si quieres hablar.';
  }

  @override
  String homeGreetingLateNight(String name) {
    return 'Hola $name ⭐ ¿Todavía despierto? Te escucho.';
  }

  @override
  String get appTagline => 'una lucecita para ti';

  @override
  String get onboardingSkip => 'Saltar intro';

  @override
  String get onboardingTitle1 => 'Un espacio gentil,\nsolo para ti';

  @override
  String get onboardingSubtitle1 =>
      'Revisa cómo te sientes —\nsin presión, solo un momento tranquilo.';

  @override
  String get onboardingTitle2 => 'Conoce a Luna,\ntu compañera';

  @override
  String get onboardingSubtitle2 =>
      'Una compañera de IA amable para\nreflexionar, no una guía profesional.';

  @override
  String get onboardingTitle3 => 'Pasos pequeños,\ncrecimiento real';

  @override
  String get onboardingSubtitle3 =>
      'Preséntate por ti cada día y\nobserva cómo algo hermoso crece.';

  @override
  String get loginWelcomeBack => 'Bienvenido de nuevo';

  @override
  String get loginSubtitle => 'Luna está aquí cuando tú lo estés';

  @override
  String get loginCta => 'Hablar con Luna';

  @override
  String get loginSignUpPrompt => '¿No tienes cuenta? ';

  @override
  String get loginSignUpAction => 'Empezar a crecer';

  @override
  String get registerTitle => 'Empieza tu camino';

  @override
  String get registerSubtitle => 'Luna está lista para escucharte';

  @override
  String get registerCta => 'Empezar a crecer';

  @override
  String get registerSignInPrompt => '¿Ya tienes cuenta? ';

  @override
  String get registerSignInAction => 'Iniciar sesión';

  @override
  String get authContinueAsGuest => 'Continuar como invitado';

  @override
  String get guestWarningTitle => 'Un aviso rápido';

  @override
  String get guestWarningMessage =>
      'Como invitado, tus entradas no se guardan al cerrar la app. Puedes registrarte cuando quieras para conservarlas y tu racha.';

  @override
  String get guestWarningRegisterInstead => 'Registrarme mejor';

  @override
  String get authLogOut => 'Cerrar sesión';

  @override
  String get profileGuestLogInLabel => 'Iniciar sesión';

  @override
  String get profileGuestRegisterLabel => 'Registrarse';

  @override
  String get authEmailLabel => 'Correo';

  @override
  String get authEmailHint => 'tu@email.com';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordHint => '••••••••';

  @override
  String get authFullNameLabel => 'Nombre completo';

  @override
  String get authFullNameHint => 'Tu nombre';

  @override
  String get authForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get authOrDivider => 'o';

  @override
  String get forgotPasswordTitle => 'Restablece tu contraseña';

  @override
  String get forgotPasswordSubtitle =>
      'Ingresa tu correo y Luna te enviará un enlace para volver a entrar.';

  @override
  String get forgotPasswordCta => 'Enviar enlace';

  @override
  String get forgotPasswordSuccessTitle => 'Revisa tu correo';

  @override
  String get forgotPasswordSuccessSubtitle =>
      'Enviamos un enlace para restablecer tu contraseña. Síguelo para crear una nueva.';

  @override
  String get forgotPasswordBackToLogin => 'Volver al inicio de sesión';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authSignUpWithGoogle => 'Registrarse con Google';

  @override
  String get passwordStrengthTooShort => 'Muy corta';

  @override
  String get passwordStrengthGettingThere => 'Casi';

  @override
  String get passwordStrengthStrong => 'Fuerte';

  @override
  String get authEmailInvalid => 'Ingresa un correo válido';

  @override
  String get authPasswordTooShort =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get authConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get authConfirmPasswordHint => 'Vuelve a escribir tu contraseña';

  @override
  String get authConfirmPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get authFieldRequired => 'Este campo es obligatorio';

  @override
  String get ageConfirmationLabel => 'Tengo 18 años o más';

  @override
  String get ageConfirmationError =>
      'Confirma que tienes 18 años o más para continuar';

  @override
  String get ageConfirmationDialogTitle => 'Una cosa más';

  @override
  String get ageConfirmationDialogMessage =>
      'Confirma que tienes 18 años o más para usar Luna.';

  @override
  String get ageConfirmationDialogConfirm => 'Tengo 18 o más';

  @override
  String get ageConfirmationDialogDecline => 'No tengo 18';

  @override
  String get ageConfirmationDeclinedMessage =>
      'Tu cuenta se eliminó porque no puedes confirmar que tienes 18 años o más.';

  @override
  String get authErrorUserNotFound => 'No hay una cuenta con este correo.';

  @override
  String get authErrorWrongPassword => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorEmailInUse => 'Ya existe una cuenta con este correo.';

  @override
  String get authErrorInvalidEmail => 'Ingresa un correo válido.';

  @override
  String get authErrorWeakPassword =>
      'La contraseña es muy débil. Usa al menos 6 caracteres.';

  @override
  String get authErrorUserDisabled => 'Esta cuenta ha sido deshabilitada.';

  @override
  String get authErrorTooManyRequests =>
      'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get authErrorNetworkFailed => 'Sin conexión. Revisa tu red.';

  @override
  String get authErrorGeneric => 'La autenticación falló. Inténtalo de nuevo.';

  @override
  String get authErrorLoginFailed =>
      'El inicio de sesión falló. Inténtalo de nuevo.';

  @override
  String get authErrorRegisterFailed =>
      'El registro falló. Inténtalo de nuevo.';

  @override
  String get authErrorLogoutFailed =>
      'No se pudo cerrar sesión. Inténtalo de nuevo.';

  @override
  String get authErrorGoogleSyncFailed =>
      'Entraste con Google, pero no se pudo sincronizar tu cuenta. Inténtalo de nuevo.';

  @override
  String get authErrorGoogleSignInFailed =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get authErrorResetEmailFailed =>
      'No se pudo enviar el correo de restablecimiento. Inténtalo de nuevo.';

  @override
  String get authErrorSyncLanguageFailed =>
      'No se pudo sincronizar el idioma preferido.';

  @override
  String get moodLabelHappy => 'Feliz';

  @override
  String get moodLabelSad => 'Triste';

  @override
  String get moodLabelAngry => 'Enojado';

  @override
  String get moodLabelAnxious => 'Inquieto';

  @override
  String get moodLabelCalm => 'Tranquilo';

  @override
  String get moodLabelExcited => 'Emocionado';

  @override
  String get moodLabelGrateful => 'Agradecido';

  @override
  String get moodLabelHopeful => 'Esperanzado';

  @override
  String get moodLabelLonely => 'Solo';

  @override
  String get moodLabelNeutral => 'Neutral';

  @override
  String get moodLabelScared => 'Asustado';

  @override
  String get moodLabelBurnout => 'Agotado';

  @override
  String get moodLabelContentPeaceful => 'Contento y en paz';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonTalkToLuna => 'Hablar con Luna';

  @override
  String get commonSavedToQuotesSnack => 'Guardado en citas 🌿';

  @override
  String get chatOfflineSnack =>
      'Parece que no hay conexión — inténtalo cuando vuelvas 🌙';

  @override
  String get commonDismissBarrierLabel => 'Cerrar';

  @override
  String get lunaName => 'Luna';

  @override
  String get lunaAiSubtitle => 'Compañera de IA';

  @override
  String get navHomeLabel => 'Inicio';

  @override
  String get navJournalLabel => 'Diario';

  @override
  String get navProfileLabel => 'Perfil';

  @override
  String get moodEntryDeleteAllTitle => '¿Eliminar todas las entradas?';

  @override
  String get moodEntryDeleteAllMessage =>
      'Esto elimina tus entradas del diario y lo que Luna recuerda de tus chats. Tus dibujos, citas y historial de Sudoku se quedan en este dispositivo.';

  @override
  String get moodEntryDeleteAllConfirm => 'Eliminar todo';

  @override
  String get moodEntryDeleteAllFailedSnack =>
      'No se pudieron eliminar tus entradas — inténtalo de nuevo.';

  @override
  String get homeMoodPromptLabel => '¿Cómo te sientes hoy?';

  @override
  String get homeThoughtsLabelSad => '¿Qué te pesa?';

  @override
  String get homeThoughtsLabelLonely => '¿Qué has tenido en mente?';

  @override
  String get homeThoughtsLabelAngry => '¿Qué lo provocó?';

  @override
  String get homeThoughtsLabelWorried => '¿Qué te preocupa?';

  @override
  String get homeThoughtsLabelBurnout => '¿Qué te ha drenado?';

  @override
  String get homeThoughtsLabelNeutralGood => '¿Qué está pasando hoy?';

  @override
  String get homeThoughtsLabelFeelGood => '¿Qué te hace sentir bien?';

  @override
  String get homeThoughtsLabelGrateful => '¿Por qué estás agradecido?';

  @override
  String get homeThoughtsLabelHopeful => '¿Qué esperas con ilusión?';

  @override
  String get homeThoughtsLabelDefault => 'Cuéntame qué pasa...';

  @override
  String get homeMoodRequiredSnack => 'Primero elige tu estado de ánimo';

  @override
  String get homeThoughtsRequiredSnack => 'Comparte un poco de lo que piensas';

  @override
  String get homeThoughtsHint => 'Qué tienes en mente hoy...';

  @override
  String get homeThoughtsEncouragementStart => 'Qué tienes en mente... 🌱';

  @override
  String get homeThoughtsEncouragementContinue => 'Sigue...';

  @override
  String get homeThoughtsEncouragementOpeningUp => 'Te estás abriendo 🌿';

  @override
  String get homeThoughtsEncouragementBeautiful => 'Hermosa reflexión 🌸';

  @override
  String get homeThoughtsEncouragementListening => 'Luna te escucha 💜';

  @override
  String get homeRecentEntriesLabel => 'Recuerdos recientes';

  @override
  String get homeSeeAllLabel => 'Ver línea de tiempo';

  @override
  String get homeStreakMotivationStart =>
      'Los momentos pequeños se vuelven hábitos con sentido.';

  @override
  String get homeStreakMotivationActive =>
      'Has estado presente por ti cada día.';

  @override
  String get homeStreakMotivationMilestone => 'Un día más y tu planta crece.';

  @override
  String homeDaysStreakChip(int streak) {
    return 'Racha de $streak días';
  }

  @override
  String homeNextMilestoneHint(int days, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días más para $milestone 🌱',
      one: '1 día más para $milestone 🌱',
    );
    return '$_temp0';
  }

  @override
  String get weeklyLetterBannerTitle => 'Tu carta semanal';

  @override
  String get weeklyLetterScreenTitle => 'Carta semanal';

  @override
  String get weeklyLetterWaitingMessage =>
      'Sigue escribiendo — tu carta estará lista al final de la semana.';

  @override
  String get weeklyLetterErrorMessage =>
      'No se pudo cargar tu carta. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get weeklyLetterRetry => 'Reintentar carta semanal';

  @override
  String get weeklyLetterShowLess => 'Ver menos';

  @override
  String get weeklyLetterReadMore => 'Leer más';

  @override
  String weeklyLetterEntriesChip(int count) {
    return '$count entradas';
  }

  @override
  String weeklyLetterStreakChip(int count) {
    return '🔥 Racha de $count días';
  }

  @override
  String journalDayStreakLabel(int count) {
    return 'Racha de $count días';
  }

  @override
  String get journalSearchHint => 'Buscar entradas...';

  @override
  String get journalCardOptionsColorLabel => 'color de tarjeta';

  @override
  String get journalCardOptionsPinLabel => 'fijar esta entrada';

  @override
  String get journalCardOptionsDeleteLabel => 'eliminar entrada';

  @override
  String get journalCardOptionsDeleteTitle => '¿Eliminar esta entrada?';

  @override
  String get journalCardOptionsDeleteMessage =>
      'Se quitará de tu diario de forma permanente.';

  @override
  String get journalGridTitle => 'tu diario';

  @override
  String get journalGridSubtitle => 'una pequeña colección de tus días';

  @override
  String get journalEmptyStateTitle => 'Aún no hay diario';

  @override
  String get journalGridEmptyMessage =>
      'Toda historia empieza con una sola página.';

  @override
  String get journalActionFailedSnack =>
      'No se pudo guardar ese cambio — inténtalo de nuevo.';

  @override
  String get timelineTitle => 'Línea de tiempo';

  @override
  String get timelineFilterAllMoods => 'Todos los ánimos';

  @override
  String get timelineFilterAllMonths => 'Todos los meses';

  @override
  String get timelineNoResultsTitle => 'Nada por aquí aún';

  @override
  String get timelineNoResultsMessage =>
      'Prueba otro ánimo, mes o palabra de búsqueda.';

  @override
  String get timelineReflection1 =>
      '🌸 La primavera trajo muchos momentos de esperanza.';

  @override
  String get timelineReflection2 =>
      '🌙 Has recorrido un largo camino desde esos días.';

  @override
  String get timelineReflection3 =>
      '🍂 Tus días más calmados son cada vez más frecuentes.';

  @override
  String get timelineReflection4 =>
      '☀️ Cada entrada aquí es un pequeño acto de presentarte.';

  @override
  String get journalActivityBreathing => 'tomó un respiro';

  @override
  String get journalActivityPuzzle => 'jugó un puzzle';

  @override
  String get journalActivityDrawing => 'hizo un dibujito';

  @override
  String get quotesScreenTitle => 'Citas guardadas';

  @override
  String get quotesLoadingMessage => 'Cargando citas guardadas...';

  @override
  String get quotesEmptyTitle => 'Aún no hay citas guardadas';

  @override
  String get quotesEmptySubtitle =>
      'Las citas que guardes se quedan aquí, en este dispositivo.';

  @override
  String get quotesDeleteTitle => '¿Eliminar cita?';

  @override
  String get quotesDeleteMessage => 'Esto quitará la cita guardada.';

  @override
  String get quotesDeletedSnack => 'Cita eliminada';

  @override
  String get quotesUndoAction => 'Deshacer';

  @override
  String get quotesLoadErrorMessage =>
      'Luna no pudo cargar tus citas guardadas ahora.';

  @override
  String get responseTryAgainButton => 'Intentar de nuevo';

  @override
  String get responseGenericErrorMessage =>
      'Algo salió mal de nuestro lado — intentémoslo otra vez.';

  @override
  String get responseGuestBlockedTitle => 'Hagámoslo oficial';

  @override
  String get responseGuestBlockedMessage =>
      'Me encantaría hablarlo contigo, pero primero necesitas una cuenta — solo toma un momento, y estaré aquí.';

  @override
  String get responseGuestBlockedButton => 'Inicia sesión para hablar con Luna';

  @override
  String get responseShareButton => 'Compartir';

  @override
  String get responseDoneLabel => 'Listo';

  @override
  String get responseKeepChattingLabel => 'Seguir conversando';

  @override
  String get responseMoodTagExpressing => 'Expresando';

  @override
  String get responseMoodTagReflecting => 'Reflexionando';

  @override
  String get responseMoodTagGrowing => 'Creciendo';

  @override
  String get responseThinkingLabel => 'Luna está pensando';

  @override
  String get responseShareCardHeading => 'Luna dice';

  @override
  String get responseYourMoodLabel => 'TU ÁNIMO';

  @override
  String get responseLunaSaysLabel => 'LUNA DICE';

  @override
  String get responseSaveQuoteTooltip => 'Guardar cita';

  @override
  String get responseCopiedToClipboardSnack => 'Copiado al portapapeles 🌿';

  @override
  String get lunaSubtitle => 'Tu compañera de journaling';

  @override
  String get afterFeelingPromptLabel => '¿Cómo te sientes después de esto?';

  @override
  String get afterFeelingCalmLabel => 'Tranquilo';

  @override
  String get afterFeelingCalmMessage => 'Gracias por hacerte un espacio.';

  @override
  String get afterFeelingLovedLabel => 'Querido';

  @override
  String get afterFeelingLovedMessage => 'Mereces todo ese cariño. Guárdalo.';

  @override
  String get afterFeelingBetterLabel => 'Mejor';

  @override
  String get afterFeelingBetterMessage =>
      'Gracias por tomarte un momento para reflexionar.';

  @override
  String get afterFeelingStillSadLabel => 'Aún triste';

  @override
  String get afterFeelingStillSadMessage =>
      'Está bien seguir sintiéndote así. Tómate tu tiempo y busca a alguien de confianza si quieres apoyo.';

  @override
  String afterFeelingYouAreFeeling(String label) {
    return 'Te sientes $label';
  }

  @override
  String get afterFeelingTakeYourTime => 'Tómate tu tiempo';

  @override
  String get afterFeelingTalkToLunaAgain => 'Hablar otra vez con Luna';

  @override
  String get afterFeelingThankYouLuna => 'Gracias, Luna';

  @override
  String get afterFeelingImOkay => 'Estaré bien';

  @override
  String get moodChoicePrompt => '¿qué te vendría bien ahora?';

  @override
  String get moodChoiceSubPrompt => 'lo que se sienta bien ahora';

  @override
  String get moodChoiceTalkSubtitle => 'comparte lo que tienes en mente';

  @override
  String get moodChoiceBreatheTitle => 'Respira con Luna';

  @override
  String get moodChoiceBreatheSubtitle => 'una respiración lenta y guiada';

  @override
  String get moodChoiceDrawTitle => 'Dibujo libre';

  @override
  String get moodChoiceDrawSubtitle => 'sin presión, solo color';

  @override
  String get moodChoiceSudokuTitle => 'Sudoku';

  @override
  String get moodChoiceSudokuSubtitle => 'un puzzle pequeño y calmado';

  @override
  String get chatInputHint => 'Comparte lo que tienes en mente...';

  @override
  String get chatEmptyStateMessage =>
      'Hola, soy Luna 💜\nCuéntame cómo te sientes.';

  @override
  String get chatTypingLabel => 'Luna está escribiendo';

  @override
  String get chatSessionEndGladMessage =>
      'Me alegra que te hayas tomado un momento 💜';

  @override
  String get chatSessionEndSavedMessage =>
      'Esta sesión se guardó en tu diario.';

  @override
  String get chatBackToHomeButton => 'Volver al inicio';

  @override
  String get chatReportTitle => '¿Qué tiene de malo esta respuesta?';

  @override
  String get chatReportReasonOffensive => 'Ofensiva o dañina';

  @override
  String get chatReportReasonInaccurate => 'Inexacta o poco útil';

  @override
  String get chatReportReasonUncomfortable => 'Me hizo sentir incómodo';

  @override
  String get chatReportReasonOther => 'Otro';

  @override
  String get chatReportCommentHint =>
      '¿Algo más que quieras contarnos? (opcional)';

  @override
  String get chatReportSubmitButton => 'Enviar reporte';

  @override
  String get chatReportSuccessSnack => 'Gracias, tu reporte fue enviado.';

  @override
  String get chatReportErrorSnack => 'Algo salió mal — inténtalo de nuevo.';

  @override
  String get sudokuHowToPlayTitle => 'Cómo jugar';

  @override
  String get sudokuHowToPlayMessage =>
      'Llena cada fila, columna y cuadro 3x3 con los dígitos 1-9, sin repetir. Cambia a modo Candidato para anotar posibilidades, y activa el modo automático para que el juego limpie las notas por ti.';

  @override
  String get sudokuGotIt => 'Entendido';

  @override
  String get sudokuNewGameMenuItem => 'Nueva partida';

  @override
  String get sudokuDifficultyEasy => 'Fácil';

  @override
  String sudokuMistakesLabel(int mistakes, int max) {
    return 'Errores: $mistakes/$max';
  }

  @override
  String get sudokuPausedLabel => 'en pausa';

  @override
  String get sudokuDoneButton => 'listo';

  @override
  String get sudokuOutcomeSuccessMessage => '¡Lo lograste! 🌟';

  @override
  String get sudokuOutcomeFailMessage =>
      'No pasa nada, algunos puzzles son difíciles 🌱';

  @override
  String get sudokuResultSaveFailedNotice =>
      'No se pudo guardar esta ronda en tu historial — no pasa nada, sigue jugando!';

  @override
  String get sudokuGenerationFailedMessage =>
      'No se pudo armar un puzzle ahora.';

  @override
  String get sudokuOutcomeNewGameButton => 'Nueva partida';

  @override
  String get sudokuOutcomeBackButton => 'Atrás';

  @override
  String get sudokuAutoCandidateModeLabel => 'Modo candidato automático';

  @override
  String get sudokuNormalModeLabel => 'Normal';

  @override
  String get sudokuCandidateModeLabel => 'Candidato';

  @override
  String get drawTopBarTitle => 'dibujo libre';

  @override
  String get drawUndoButton => 'deshacer';

  @override
  String get drawClearButton => 'limpiar';

  @override
  String get drawSavedSnack => 'Dibujo guardado en tu perfil';

  @override
  String get drawSaveErrorSnack =>
      'No se pudo guardar tu dibujo — inténtalo en un momento.';

  @override
  String get drawTalkToLunaLink => '¿quieres hablar con luna ahora?';

  @override
  String get drawViewerTitle => 'tu dibujo';

  @override
  String get profileTitle => 'Mi perfil';

  @override
  String get profileSubtitle => 'Amigo de Luna';

  @override
  String get profileGuestSubtitle => 'Solo de visita como invitado';

  @override
  String get profileFallbackName => 'Amigo';

  @override
  String get profileQuotesEmptySubtitle =>
      'Las citas que guardes se quedan aquí, en este dispositivo.';

  @override
  String get profileSettingsSectionLabel => 'AJUSTES';

  @override
  String get profileSettingsAppearance => 'Apariencia';

  @override
  String get profileSettingsLanguage => 'Idioma';

  @override
  String get languageChangeFailedSnack =>
      'No se pudo cambiar el idioma — inténtalo de nuevo.';

  @override
  String get profileJournalDataSectionLabel => 'DATOS DEL DIARIO';

  @override
  String get profileDeleteAllEntriesLabel =>
      'Eliminar todas las entradas del diario';

  @override
  String get profileAccountSectionLabel => 'CUENTA';

  @override
  String get profileDeleteAccountLabel => 'Eliminar cuenta';

  @override
  String get accountDeleteTitle => '¿Eliminar tu cuenta de forma permanente?';

  @override
  String get accountDeleteMessage =>
      'Esto elimina permanentemente tu cuenta y todo lo asociado — entradas del diario, citas, dibujos e historial de sudoku — de nuestros servidores y de este dispositivo. No se puede deshacer, y es distinto a eliminar solo tus entradas del diario.';

  @override
  String get accountDeleteConfirm => 'Eliminar cuenta';

  @override
  String get accountDeleteFailedSnack =>
      'No se pudo eliminar tu cuenta — inténtalo de nuevo.';

  @override
  String get profileDrawingsTitle => 'Mis dibujos';

  @override
  String get profileDrawingsErrorSubtitle =>
      'No se pudieron cargar tus dibujos ahora — vuelve en un rato.';

  @override
  String get profileDrawingsEmptySubtitle =>
      'Tu creatividad tiene un hogar aquí.';

  @override
  String get profileDrawingDeletedSnack => 'Dibujo eliminado';

  @override
  String get profileSudokuHistoryTitle => 'Historial de Sudoku';

  @override
  String get profileSudokuHistoryErrorSubtitle =>
      'No se pudo cargar tu historial de Sudoku ahora — vuelve en un rato.';

  @override
  String get profileSudokuHistoryEmptySubtitle =>
      'Juega una partida de Sudoku para ver tus resultados aquí';

  @override
  String get profileSudokuResultDeletedSnack => 'Resultado eliminado';

  @override
  String get profileSudokuRelativeToday => 'Hoy';

  @override
  String get profileSudokuRelativeYesterday => 'Ayer';

  @override
  String get profileSudokuSolvedIt => 'Lo resolvió';

  @override
  String get profileSudokuGaveItAGo => 'Lo intentó';

  @override
  String profileSudokuRelativeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'hace $days días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String profileSudokuMistakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get breathingHeaderLabel => 'Respira con Luna';

  @override
  String get breathingPhaseIn => 'Inhala';

  @override
  String get breathingPhaseOut => 'Exhala';

  @override
  String breathingPhaseSecondsRemaining(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get breathingConfigErrorMessage =>
      'No se pudo cargar el ejercicio de respiración — intentémoslo de nuevo.';

  @override
  String get affirmationHeader => 'Una palabra de Luna 💙';

  @override
  String get affirmationSubheader => 'Una tarjeta personalizada solo para ti';

  @override
  String get affirmationSignature => '— Luna 🌿';

  @override
  String get affirmationNextCardButton => 'Siguiente tarjeta ↻';

  @override
  String get affirmationPrimaryStartBreathing => 'Empezar a respirar';

  @override
  String get affirmationPrimaryStartDrawing => 'Empezar a dibujar';

  @override
  String get affirmationPrimaryPlaySudoku => 'Jugar Sudoku';

  @override
  String get lunaCheckInTitle => '¿Te sientes un poco más ligero?';

  @override
  String get lunaCheckInSubtitle => 'Estoy aquí si quieres hablar más.';

  @override
  String get lunaCheckInDismiss => 'Por ahora estoy bien';

  @override
  String get streakCelebrationKeepGoingButton => 'seguir';

  @override
  String get chatSendFailedMessages0 =>
      'Luna no puede responder ahora. ¿Lo intentamos en un minuto?';

  @override
  String get chatSendFailedMessages1 =>
      'Algo se interpuso y Luna no pudo responder. Otro intento en un minuto podría funcionar 🌙';

  @override
  String get chatSendFailedMessages2 =>
      'Ese mensaje no se envió. ¿Lo intentas de nuevo en un minuto?';

  @override
  String get chatSendFailedMessages3 =>
      'Luna tiene problemas para responder ahora. Inténtalo en breve.';

  @override
  String get chatSendFailedMessages4 =>
      'No hubo respuesta ahora. Espera un momento e inténtalo de nuevo 💜';

  @override
  String get streakCelebrationAffirmations0 =>
      'Toda una semana cuidándote. Luna lo notó 🌸';

  @override
  String get streakCelebrationAffirmations1 =>
      'Siete días eligiéndote, un pensamiento a la vez.';

  @override
  String get streakCelebrationAffirmations2 =>
      'Seguiste volviendo — ese es el secreto, en realidad.';

  @override
  String get streakCelebrationAffirmations3 =>
      'Luna se alegra de que sigas aquí, día tras día.';

  @override
  String get streakCelebrationAffirmations4 => 'Así se ve cuidarte. Sigue así.';

  @override
  String get streakCelebrationAffirmations5 =>
      'Una semana completa, con calma y honestidad. Vale la pena celebrarlo.';

  @override
  String streakCelebrationNextMilestone(int days) {
    return '$days días hasta tu próximo hito';
  }

  @override
  String get streakCelebrationAllMilestonesReached =>
      'Alcanzaste todos los hitos — ¡increíble!';

  @override
  String get streakCelebrationEyebrowLabel => 'Días de racha';

  @override
  String get streakCelebrationProgressSemanticLabel =>
      'Progreso hacia tu próximo hito';

  @override
  String get streakGrowthStageSeedLabel => 'Semilla 🌱';

  @override
  String get streakGrowthStageSproutLabel => 'Brote 🌿';

  @override
  String get streakGrowthStagePlantLabel => 'Creciendo 🪴';

  @override
  String get streakGrowthStageBlossomLabel => 'Flor 🌺';

  @override
  String get streakGrowthStageBloomingLabel => 'En flor 🌸';

  @override
  String get authSuccessTitle => '¡Ya estás dentro!';

  @override
  String get authSuccessMessage => 'Luna se alegra de que estés aquí.';

  @override
  String get startupErrorMessage =>
      'Hmm, algo nos interrumpió mientras preparábamos todo.';

  @override
  String get startupErrorSubtext => 'Inténtalo de nuevo en un momento.';

  @override
  String get startupErrorRetry => 'Intentar de nuevo';
}
