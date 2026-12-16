import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Luna'**
  String get appName;

  /// No description provided for @themeModeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeModeDark;

  /// No description provided for @themeModeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeModeSystem;

  /// No description provided for @responseScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Respuesta de Luna'**
  String get responseScreenTitle;

  /// No description provided for @streakDaysWithLuna.
  ///
  /// In es, this message translates to:
  /// **'{days} días con Luna 🌸'**
  String streakDaysWithLuna(int days);

  /// No description provided for @homeGreetingMessage.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches, {name} 🌙 {streak} días seguidos — eso es algo de lo que estar orgulloso.'**
  String homeGreetingMessage(String name, int streak);

  /// No description provided for @homeGreetingNoEntries.
  ///
  /// In es, this message translates to:
  /// **'Hola {name}, soy Luna. Estoy aquí cuando quieras hablar 🌱'**
  String homeGreetingNoEntries(String name);

  /// No description provided for @homeGreetingMorningStreak.
  ///
  /// In es, this message translates to:
  /// **'¡Buenos días, {name}! Racha de {streak} días — qué bonito 🌸'**
  String homeGreetingMorningStreak(String name, int streak);

  /// No description provided for @homeGreetingMorning.
  ///
  /// In es, this message translates to:
  /// **'Buenos días, {name} ☀️ ¿Qué sientes hoy?'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Hola {name} 🌤️ ¿Cómo va tu día?'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEveningNoStreak.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches, {name} 🌙 Estoy aquí si quieres hablar.'**
  String homeGreetingEveningNoStreak(String name);

  /// No description provided for @homeGreetingLateNight.
  ///
  /// In es, this message translates to:
  /// **'Hola {name} ⭐ ¿Todavía despierto? Te escucho.'**
  String homeGreetingLateNight(String name);

  /// No description provided for @appTagline.
  ///
  /// In es, this message translates to:
  /// **'una lucecita para ti'**
  String get appTagline;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar intro'**
  String get onboardingSkip;

  /// No description provided for @onboardingTitle1.
  ///
  /// In es, this message translates to:
  /// **'Un espacio gentil,\nsolo para ti'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In es, this message translates to:
  /// **'Revisa cómo te sientes —\nsin presión, solo un momento tranquilo.'**
  String get onboardingSubtitle1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In es, this message translates to:
  /// **'Conoce a Luna,\ntu compañera'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSubtitle2.
  ///
  /// In es, this message translates to:
  /// **'Una compañera de IA amable para\nreflexionar, no una guía profesional.'**
  String get onboardingSubtitle2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In es, this message translates to:
  /// **'Pasos pequeños,\ncrecimiento real'**
  String get onboardingTitle3;

  /// No description provided for @onboardingSubtitle3.
  ///
  /// In es, this message translates to:
  /// **'Preséntate por ti cada día y\nobserva cómo algo hermoso crece.'**
  String get onboardingSubtitle3;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido de nuevo'**
  String get loginWelcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Luna está aquí cuando tú lo estés'**
  String get loginSubtitle;

  /// No description provided for @loginCta.
  ///
  /// In es, this message translates to:
  /// **'Hablar con Luna'**
  String get loginCta;

  /// No description provided for @loginSignUpPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? '**
  String get loginSignUpPrompt;

  /// No description provided for @loginSignUpAction.
  ///
  /// In es, this message translates to:
  /// **'Empezar a crecer'**
  String get loginSignUpAction;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza tu camino'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Luna está lista para escucharte'**
  String get registerSubtitle;

  /// No description provided for @registerCta.
  ///
  /// In es, this message translates to:
  /// **'Empezar a crecer'**
  String get registerCta;

  /// No description provided for @registerSignInPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? '**
  String get registerSignInPrompt;

  /// No description provided for @registerSignInAction.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get registerSignInAction;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In es, this message translates to:
  /// **'Continuar como invitado'**
  String get authContinueAsGuest;

  /// No description provided for @guestWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Un aviso rápido'**
  String get guestWarningTitle;

  /// No description provided for @guestWarningMessage.
  ///
  /// In es, this message translates to:
  /// **'Como invitado, tus entradas no se guardan al cerrar la app. Puedes registrarte cuando quieras para conservarlas y tu racha.'**
  String get guestWarningMessage;

  /// No description provided for @guestWarningRegisterInstead.
  ///
  /// In es, this message translates to:
  /// **'Registrarme mejor'**
  String get guestWarningRegisterInstead;

  /// No description provided for @authLogOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get authLogOut;

  /// No description provided for @profileGuestLogInLabel.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get profileGuestLogInLabel;

  /// No description provided for @profileGuestRegisterLabel.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get profileGuestRegisterLabel;

  /// No description provided for @authEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In es, this message translates to:
  /// **'tu@email.com'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In es, this message translates to:
  /// **'••••••••'**
  String get authPasswordHint;

  /// No description provided for @authFullNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get authFullNameHint;

  /// No description provided for @authForgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get authForgotPassword;

  /// No description provided for @authOrDivider.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get authOrDivider;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Restablece tu contraseña'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo y Luna te enviará un enlace para volver a entrar.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordCta.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get forgotPasswordCta;

  /// No description provided for @forgotPasswordSuccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo'**
  String get forgotPasswordSuccessTitle;

  /// No description provided for @forgotPasswordSuccessSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Enviamos un enlace para restablecer tu contraseña. Síguelo para crear una nueva.'**
  String get forgotPasswordSuccessSubtitle;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesión'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authSignUpWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Registrarse con Google'**
  String get authSignUpWithGoogle;

  /// No description provided for @passwordStrengthTooShort.
  ///
  /// In es, this message translates to:
  /// **'Muy corta'**
  String get passwordStrengthTooShort;

  /// No description provided for @passwordStrengthGettingThere.
  ///
  /// In es, this message translates to:
  /// **'Casi'**
  String get passwordStrengthGettingThere;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In es, this message translates to:
  /// **'Fuerte'**
  String get passwordStrengthStrong;

  /// No description provided for @authEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get authPasswordTooShort;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a escribir tu contraseña'**
  String get authConfirmPasswordHint;

  /// No description provided for @authConfirmPasswordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get authConfirmPasswordMismatch;

  /// No description provided for @authFieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio'**
  String get authFieldRequired;

  /// No description provided for @ageConfirmationLabel.
  ///
  /// In es, this message translates to:
  /// **'Tengo 18 años o más'**
  String get ageConfirmationLabel;

  /// No description provided for @ageConfirmationError.
  ///
  /// In es, this message translates to:
  /// **'Confirma que tienes 18 años o más para continuar'**
  String get ageConfirmationError;

  /// No description provided for @ageConfirmationDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Una cosa más'**
  String get ageConfirmationDialogTitle;

  /// No description provided for @ageConfirmationDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Confirma que tienes 18 años o más para usar Luna.'**
  String get ageConfirmationDialogMessage;

  /// No description provided for @ageConfirmationDialogConfirm.
  ///
  /// In es, this message translates to:
  /// **'Tengo 18 o más'**
  String get ageConfirmationDialogConfirm;

  /// No description provided for @ageConfirmationDialogDecline.
  ///
  /// In es, this message translates to:
  /// **'No tengo 18'**
  String get ageConfirmationDialogDecline;

  /// No description provided for @ageConfirmationDeclinedMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se eliminó porque no puedes confirmar que tienes 18 años o más.'**
  String get ageConfirmationDeclinedMessage;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In es, this message translates to:
  /// **'No hay una cuenta con este correo.'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con este correo.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es muy débil. Usa al menos 6 caracteres.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta ha sido deshabilitada.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Inténtalo más tarde.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetworkFailed.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu red.'**
  String get authErrorNetworkFailed;

  /// No description provided for @authErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'La autenticación falló. Inténtalo de nuevo.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorLoginFailed.
  ///
  /// In es, this message translates to:
  /// **'El inicio de sesión falló. Inténtalo de nuevo.'**
  String get authErrorLoginFailed;

  /// No description provided for @authErrorRegisterFailed.
  ///
  /// In es, this message translates to:
  /// **'El registro falló. Inténtalo de nuevo.'**
  String get authErrorRegisterFailed;

  /// No description provided for @authErrorLogoutFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cerrar sesión. Inténtalo de nuevo.'**
  String get authErrorLogoutFailed;

  /// No description provided for @authErrorGoogleSyncFailed.
  ///
  /// In es, this message translates to:
  /// **'Entraste con Google, pero no se pudo sincronizar tu cuenta. Inténtalo de nuevo.'**
  String get authErrorGoogleSyncFailed;

  /// No description provided for @authErrorGoogleSignInFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión con Google. Inténtalo de nuevo.'**
  String get authErrorGoogleSignInFailed;

  /// No description provided for @authErrorResetEmailFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el correo de restablecimiento. Inténtalo de nuevo.'**
  String get authErrorResetEmailFailed;

  /// No description provided for @authErrorSyncLanguageFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar el idioma preferido.'**
  String get authErrorSyncLanguageFailed;

  /// No description provided for @moodLabelHappy.
  ///
  /// In es, this message translates to:
  /// **'Feliz'**
  String get moodLabelHappy;

  /// No description provided for @moodLabelSad.
  ///
  /// In es, this message translates to:
  /// **'Triste'**
  String get moodLabelSad;

  /// No description provided for @moodLabelAngry.
  ///
  /// In es, this message translates to:
  /// **'Enojado'**
  String get moodLabelAngry;

  /// No description provided for @moodLabelAnxious.
  ///
  /// In es, this message translates to:
  /// **'Inquieto'**
  String get moodLabelAnxious;

  /// No description provided for @moodLabelCalm.
  ///
  /// In es, this message translates to:
  /// **'Tranquilo'**
  String get moodLabelCalm;

  /// No description provided for @moodLabelExcited.
  ///
  /// In es, this message translates to:
  /// **'Emocionado'**
  String get moodLabelExcited;

  /// No description provided for @moodLabelGrateful.
  ///
  /// In es, this message translates to:
  /// **'Agradecido'**
  String get moodLabelGrateful;

  /// No description provided for @moodLabelHopeful.
  ///
  /// In es, this message translates to:
  /// **'Esperanzado'**
  String get moodLabelHopeful;

  /// No description provided for @moodLabelLonely.
  ///
  /// In es, this message translates to:
  /// **'Solo'**
  String get moodLabelLonely;

  /// No description provided for @moodLabelNeutral.
  ///
  /// In es, this message translates to:
  /// **'Neutral'**
  String get moodLabelNeutral;

  /// No description provided for @moodLabelScared.
  ///
  /// In es, this message translates to:
  /// **'Asustado'**
  String get moodLabelScared;

  /// No description provided for @moodLabelBurnout.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get moodLabelBurnout;

  /// No description provided for @moodLabelContentPeaceful.
  ///
  /// In es, this message translates to:
  /// **'Contento y en paz'**
  String get moodLabelContentPeaceful;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get commonDelete;

  /// No description provided for @commonTalkToLuna.
  ///
  /// In es, this message translates to:
  /// **'Hablar con Luna'**
  String get commonTalkToLuna;

  /// No description provided for @commonSavedToQuotesSnack.
  ///
  /// In es, this message translates to:
  /// **'Guardado en citas 🌿'**
  String get commonSavedToQuotesSnack;

  /// No description provided for @chatOfflineSnack.
  ///
  /// In es, this message translates to:
  /// **'Parece que no hay conexión — inténtalo cuando vuelvas 🌙'**
  String get chatOfflineSnack;

  /// No description provided for @commonDismissBarrierLabel.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get commonDismissBarrierLabel;

  /// No description provided for @lunaName.
  ///
  /// In es, this message translates to:
  /// **'Luna'**
  String get lunaName;

  /// No description provided for @lunaAiSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Compañera de IA'**
  String get lunaAiSubtitle;

  /// No description provided for @navHomeLabel.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHomeLabel;

  /// No description provided for @navJournalLabel.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get navJournalLabel;

  /// No description provided for @navProfileLabel.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfileLabel;

  /// No description provided for @moodEntryDeleteAllTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar todas las entradas?'**
  String get moodEntryDeleteAllTitle;

  /// No description provided for @moodEntryDeleteAllMessage.
  ///
  /// In es, this message translates to:
  /// **'Esto elimina tus entradas del diario y lo que Luna recuerda de tus chats. Tus dibujos, citas y historial de Sudoku se quedan en este dispositivo.'**
  String get moodEntryDeleteAllMessage;

  /// No description provided for @moodEntryDeleteAllConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar todo'**
  String get moodEntryDeleteAllConfirm;

  /// No description provided for @moodEntryDeleteAllFailedSnack.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron eliminar tus entradas — inténtalo de nuevo.'**
  String get moodEntryDeleteAllFailedSnack;

  /// No description provided for @homeMoodPromptLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te sientes hoy?'**
  String get homeMoodPromptLabel;

  /// No description provided for @homeThoughtsLabelSad.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te pesa?'**
  String get homeThoughtsLabelSad;

  /// No description provided for @homeThoughtsLabelLonely.
  ///
  /// In es, this message translates to:
  /// **'¿Qué has tenido en mente?'**
  String get homeThoughtsLabelLonely;

  /// No description provided for @homeThoughtsLabelAngry.
  ///
  /// In es, this message translates to:
  /// **'¿Qué lo provocó?'**
  String get homeThoughtsLabelAngry;

  /// No description provided for @homeThoughtsLabelWorried.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te preocupa?'**
  String get homeThoughtsLabelWorried;

  /// No description provided for @homeThoughtsLabelBurnout.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te ha drenado?'**
  String get homeThoughtsLabelBurnout;

  /// No description provided for @homeThoughtsLabelNeutralGood.
  ///
  /// In es, this message translates to:
  /// **'¿Qué está pasando hoy?'**
  String get homeThoughtsLabelNeutralGood;

  /// No description provided for @homeThoughtsLabelFeelGood.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te hace sentir bien?'**
  String get homeThoughtsLabelFeelGood;

  /// No description provided for @homeThoughtsLabelGrateful.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué estás agradecido?'**
  String get homeThoughtsLabelGrateful;

  /// No description provided for @homeThoughtsLabelHopeful.
  ///
  /// In es, this message translates to:
  /// **'¿Qué esperas con ilusión?'**
  String get homeThoughtsLabelHopeful;

  /// No description provided for @homeThoughtsLabelDefault.
  ///
  /// In es, this message translates to:
  /// **'Cuéntame qué pasa...'**
  String get homeThoughtsLabelDefault;

  /// No description provided for @homeMoodRequiredSnack.
  ///
  /// In es, this message translates to:
  /// **'Primero elige tu estado de ánimo'**
  String get homeMoodRequiredSnack;

  /// No description provided for @homeThoughtsRequiredSnack.
  ///
  /// In es, this message translates to:
  /// **'Comparte un poco de lo que piensas'**
  String get homeThoughtsRequiredSnack;

  /// No description provided for @homeThoughtsHint.
  ///
  /// In es, this message translates to:
  /// **'Qué tienes en mente hoy...'**
  String get homeThoughtsHint;

  /// No description provided for @homeThoughtsEncouragementStart.
  ///
  /// In es, this message translates to:
  /// **'Qué tienes en mente... 🌱'**
  String get homeThoughtsEncouragementStart;

  /// No description provided for @homeThoughtsEncouragementContinue.
  ///
  /// In es, this message translates to:
  /// **'Sigue...'**
  String get homeThoughtsEncouragementContinue;

  /// No description provided for @homeThoughtsEncouragementOpeningUp.
  ///
  /// In es, this message translates to:
  /// **'Te estás abriendo 🌿'**
  String get homeThoughtsEncouragementOpeningUp;

  /// No description provided for @homeThoughtsEncouragementBeautiful.
  ///
  /// In es, this message translates to:
  /// **'Hermosa reflexión 🌸'**
  String get homeThoughtsEncouragementBeautiful;

  /// No description provided for @homeThoughtsEncouragementListening.
  ///
  /// In es, this message translates to:
  /// **'Luna te escucha 💜'**
  String get homeThoughtsEncouragementListening;

  /// No description provided for @homeRecentEntriesLabel.
  ///
  /// In es, this message translates to:
  /// **'Recuerdos recientes'**
  String get homeRecentEntriesLabel;

  /// No description provided for @homeSeeAllLabel.
  ///
  /// In es, this message translates to:
  /// **'Ver línea de tiempo'**
  String get homeSeeAllLabel;

  /// No description provided for @homeStreakMotivationStart.
  ///
  /// In es, this message translates to:
  /// **'Los momentos pequeños se vuelven hábitos con sentido.'**
  String get homeStreakMotivationStart;

  /// No description provided for @homeStreakMotivationActive.
  ///
  /// In es, this message translates to:
  /// **'Has estado presente por ti cada día.'**
  String get homeStreakMotivationActive;

  /// No description provided for @homeStreakMotivationMilestone.
  ///
  /// In es, this message translates to:
  /// **'Un día más y tu planta crece.'**
  String get homeStreakMotivationMilestone;

  /// No description provided for @homeDaysStreakChip.
  ///
  /// In es, this message translates to:
  /// **'Racha de {streak} días'**
  String homeDaysStreakChip(int streak);

  /// No description provided for @homeNextMilestoneHint.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, one{1 día más para {milestone} 🌱} other{{days} días más para {milestone} 🌱}}'**
  String homeNextMilestoneHint(int days, int milestone);

  /// No description provided for @weeklyLetterBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu carta semanal'**
  String get weeklyLetterBannerTitle;

  /// No description provided for @weeklyLetterScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Carta semanal'**
  String get weeklyLetterScreenTitle;

  /// No description provided for @weeklyLetterWaitingMessage.
  ///
  /// In es, this message translates to:
  /// **'Sigue escribiendo — tu carta estará lista al final de la semana.'**
  String get weeklyLetterWaitingMessage;

  /// No description provided for @weeklyLetterErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar tu carta. Revisa tu conexión e inténtalo de nuevo.'**
  String get weeklyLetterErrorMessage;

  /// No description provided for @weeklyLetterRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar carta semanal'**
  String get weeklyLetterRetry;

  /// No description provided for @weeklyLetterShowLess.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get weeklyLetterShowLess;

  /// No description provided for @weeklyLetterReadMore.
  ///
  /// In es, this message translates to:
  /// **'Leer más'**
  String get weeklyLetterReadMore;

  /// No description provided for @weeklyLetterEntriesChip.
  ///
  /// In es, this message translates to:
  /// **'{count} entradas'**
  String weeklyLetterEntriesChip(int count);

  /// No description provided for @weeklyLetterStreakChip.
  ///
  /// In es, this message translates to:
  /// **'🔥 Racha de {count} días'**
  String weeklyLetterStreakChip(int count);

  /// No description provided for @journalDayStreakLabel.
  ///
  /// In es, this message translates to:
  /// **'Racha de {count} días'**
  String journalDayStreakLabel(int count);

  /// No description provided for @journalSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar entradas...'**
  String get journalSearchHint;

  /// No description provided for @journalCardOptionsColorLabel.
  ///
  /// In es, this message translates to:
  /// **'color de tarjeta'**
  String get journalCardOptionsColorLabel;

  /// No description provided for @journalCardOptionsPinLabel.
  ///
  /// In es, this message translates to:
  /// **'fijar esta entrada'**
  String get journalCardOptionsPinLabel;

  /// No description provided for @journalCardOptionsDeleteLabel.
  ///
  /// In es, this message translates to:
  /// **'eliminar entrada'**
  String get journalCardOptionsDeleteLabel;

  /// No description provided for @journalCardOptionsDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta entrada?'**
  String get journalCardOptionsDeleteTitle;

  /// No description provided for @journalCardOptionsDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'Se quitará de tu diario de forma permanente.'**
  String get journalCardOptionsDeleteMessage;

  /// No description provided for @journalGridTitle.
  ///
  /// In es, this message translates to:
  /// **'tu diario'**
  String get journalGridTitle;

  /// No description provided for @journalGridSubtitle.
  ///
  /// In es, this message translates to:
  /// **'una pequeña colección de tus días'**
  String get journalGridSubtitle;

  /// No description provided for @journalEmptyStateTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay diario'**
  String get journalEmptyStateTitle;

  /// No description provided for @journalGridEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Toda historia empieza con una sola página.'**
  String get journalGridEmptyMessage;

  /// No description provided for @journalActionFailedSnack.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar ese cambio — inténtalo de nuevo.'**
  String get journalActionFailedSnack;

  /// No description provided for @timelineTitle.
  ///
  /// In es, this message translates to:
  /// **'Línea de tiempo'**
  String get timelineTitle;

  /// No description provided for @timelineFilterAllMoods.
  ///
  /// In es, this message translates to:
  /// **'Todos los ánimos'**
  String get timelineFilterAllMoods;

  /// No description provided for @timelineFilterAllMonths.
  ///
  /// In es, this message translates to:
  /// **'Todos los meses'**
  String get timelineFilterAllMonths;

  /// No description provided for @timelineNoResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Nada por aquí aún'**
  String get timelineNoResultsTitle;

  /// No description provided for @timelineNoResultsMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueba otro ánimo, mes o palabra de búsqueda.'**
  String get timelineNoResultsMessage;

  /// No description provided for @timelineReflection1.
  ///
  /// In es, this message translates to:
  /// **'🌸 La primavera trajo muchos momentos de esperanza.'**
  String get timelineReflection1;

  /// No description provided for @timelineReflection2.
  ///
  /// In es, this message translates to:
  /// **'🌙 Has recorrido un largo camino desde esos días.'**
  String get timelineReflection2;

  /// No description provided for @timelineReflection3.
  ///
  /// In es, this message translates to:
  /// **'🍂 Tus días más calmados son cada vez más frecuentes.'**
  String get timelineReflection3;

  /// No description provided for @timelineReflection4.
  ///
  /// In es, this message translates to:
  /// **'☀️ Cada entrada aquí es un pequeño acto de presentarte.'**
  String get timelineReflection4;

  /// No description provided for @journalActivityBreathing.
  ///
  /// In es, this message translates to:
  /// **'tomó un respiro'**
  String get journalActivityBreathing;

  /// No description provided for @journalActivityPuzzle.
  ///
  /// In es, this message translates to:
  /// **'jugó un puzzle'**
  String get journalActivityPuzzle;

  /// No description provided for @journalActivityDrawing.
  ///
  /// In es, this message translates to:
  /// **'hizo un dibujito'**
  String get journalActivityDrawing;

  /// No description provided for @quotesScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Citas guardadas'**
  String get quotesScreenTitle;

  /// No description provided for @quotesLoadingMessage.
  ///
  /// In es, this message translates to:
  /// **'Cargando citas guardadas...'**
  String get quotesLoadingMessage;

  /// No description provided for @quotesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay citas guardadas'**
  String get quotesEmptyTitle;

  /// No description provided for @quotesEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las citas que guardes se quedan aquí, en este dispositivo.'**
  String get quotesEmptySubtitle;

  /// No description provided for @quotesDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar cita?'**
  String get quotesDeleteTitle;

  /// No description provided for @quotesDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'Esto quitará la cita guardada.'**
  String get quotesDeleteMessage;

  /// No description provided for @quotesDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Cita eliminada'**
  String get quotesDeletedSnack;

  /// No description provided for @quotesUndoAction.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get quotesUndoAction;

  /// No description provided for @quotesLoadErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Luna no pudo cargar tus citas guardadas ahora.'**
  String get quotesLoadErrorMessage;

  /// No description provided for @responseTryAgainButton.
  ///
  /// In es, this message translates to:
  /// **'Intentar de nuevo'**
  String get responseTryAgainButton;

  /// No description provided for @responseGenericErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal de nuestro lado — intentémoslo otra vez.'**
  String get responseGenericErrorMessage;

  /// No description provided for @responseGuestBlockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Hagámoslo oficial'**
  String get responseGuestBlockedTitle;

  /// No description provided for @responseGuestBlockedMessage.
  ///
  /// In es, this message translates to:
  /// **'Me encantaría hablarlo contigo, pero primero necesitas una cuenta — solo toma un momento, y estaré aquí.'**
  String get responseGuestBlockedMessage;

  /// No description provided for @responseGuestBlockedButton.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para hablar con Luna'**
  String get responseGuestBlockedButton;

  /// No description provided for @responseShareButton.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get responseShareButton;

  /// No description provided for @responseDoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get responseDoneLabel;

  /// No description provided for @responseKeepChattingLabel.
  ///
  /// In es, this message translates to:
  /// **'Seguir conversando'**
  String get responseKeepChattingLabel;

  /// No description provided for @responseMoodTagExpressing.
  ///
  /// In es, this message translates to:
  /// **'Expresando'**
  String get responseMoodTagExpressing;

  /// No description provided for @responseMoodTagReflecting.
  ///
  /// In es, this message translates to:
  /// **'Reflexionando'**
  String get responseMoodTagReflecting;

  /// No description provided for @responseMoodTagGrowing.
  ///
  /// In es, this message translates to:
  /// **'Creciendo'**
  String get responseMoodTagGrowing;

  /// No description provided for @responseThinkingLabel.
  ///
  /// In es, this message translates to:
  /// **'Luna está pensando'**
  String get responseThinkingLabel;

  /// No description provided for @responseShareCardHeading.
  ///
  /// In es, this message translates to:
  /// **'Luna dice'**
  String get responseShareCardHeading;

  /// No description provided for @responseYourMoodLabel.
  ///
  /// In es, this message translates to:
  /// **'TU ÁNIMO'**
  String get responseYourMoodLabel;

  /// No description provided for @responseLunaSaysLabel.
  ///
  /// In es, this message translates to:
  /// **'LUNA DICE'**
  String get responseLunaSaysLabel;

  /// No description provided for @responseSaveQuoteTooltip.
  ///
  /// In es, this message translates to:
  /// **'Guardar cita'**
  String get responseSaveQuoteTooltip;

  /// No description provided for @responseCopiedToClipboardSnack.
  ///
  /// In es, this message translates to:
  /// **'Copiado al portapapeles 🌿'**
  String get responseCopiedToClipboardSnack;

  /// No description provided for @lunaSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu compañera de journaling'**
  String get lunaSubtitle;

  /// No description provided for @afterFeelingPromptLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te sientes después de esto?'**
  String get afterFeelingPromptLabel;

  /// No description provided for @afterFeelingCalmLabel.
  ///
  /// In es, this message translates to:
  /// **'Tranquilo'**
  String get afterFeelingCalmLabel;

  /// No description provided for @afterFeelingCalmMessage.
  ///
  /// In es, this message translates to:
  /// **'Gracias por hacerte un espacio.'**
  String get afterFeelingCalmMessage;

  /// No description provided for @afterFeelingLovedLabel.
  ///
  /// In es, this message translates to:
  /// **'Querido'**
  String get afterFeelingLovedLabel;

  /// No description provided for @afterFeelingLovedMessage.
  ///
  /// In es, this message translates to:
  /// **'Mereces todo ese cariño. Guárdalo.'**
  String get afterFeelingLovedMessage;

  /// No description provided for @afterFeelingBetterLabel.
  ///
  /// In es, this message translates to:
  /// **'Mejor'**
  String get afterFeelingBetterLabel;

  /// No description provided for @afterFeelingBetterMessage.
  ///
  /// In es, this message translates to:
  /// **'Gracias por tomarte un momento para reflexionar.'**
  String get afterFeelingBetterMessage;

  /// No description provided for @afterFeelingStillSadLabel.
  ///
  /// In es, this message translates to:
  /// **'Aún triste'**
  String get afterFeelingStillSadLabel;

  /// No description provided for @afterFeelingStillSadMessage.
  ///
  /// In es, this message translates to:
  /// **'Está bien seguir sintiéndote así. Tómate tu tiempo y busca a alguien de confianza si quieres apoyo.'**
  String get afterFeelingStillSadMessage;

  /// No description provided for @afterFeelingYouAreFeeling.
  ///
  /// In es, this message translates to:
  /// **'Te sientes {label}'**
  String afterFeelingYouAreFeeling(String label);

  /// No description provided for @afterFeelingTakeYourTime.
  ///
  /// In es, this message translates to:
  /// **'Tómate tu tiempo'**
  String get afterFeelingTakeYourTime;

  /// No description provided for @afterFeelingTalkToLunaAgain.
  ///
  /// In es, this message translates to:
  /// **'Hablar otra vez con Luna'**
  String get afterFeelingTalkToLunaAgain;

  /// No description provided for @afterFeelingThankYouLuna.
  ///
  /// In es, this message translates to:
  /// **'Gracias, Luna'**
  String get afterFeelingThankYouLuna;

  /// No description provided for @afterFeelingImOkay.
  ///
  /// In es, this message translates to:
  /// **'Estaré bien'**
  String get afterFeelingImOkay;

  /// No description provided for @moodChoicePrompt.
  ///
  /// In es, this message translates to:
  /// **'¿qué te vendría bien ahora?'**
  String get moodChoicePrompt;

  /// No description provided for @moodChoiceSubPrompt.
  ///
  /// In es, this message translates to:
  /// **'lo que se sienta bien ahora'**
  String get moodChoiceSubPrompt;

  /// No description provided for @moodChoiceTalkSubtitle.
  ///
  /// In es, this message translates to:
  /// **'comparte lo que tienes en mente'**
  String get moodChoiceTalkSubtitle;

  /// No description provided for @moodChoiceBreatheTitle.
  ///
  /// In es, this message translates to:
  /// **'Respira con Luna'**
  String get moodChoiceBreatheTitle;

  /// No description provided for @moodChoiceBreatheSubtitle.
  ///
  /// In es, this message translates to:
  /// **'una respiración lenta y guiada'**
  String get moodChoiceBreatheSubtitle;

  /// No description provided for @moodChoiceDrawTitle.
  ///
  /// In es, this message translates to:
  /// **'Dibujo libre'**
  String get moodChoiceDrawTitle;

  /// No description provided for @moodChoiceDrawSubtitle.
  ///
  /// In es, this message translates to:
  /// **'sin presión, solo color'**
  String get moodChoiceDrawSubtitle;

  /// No description provided for @moodChoiceSudokuTitle.
  ///
  /// In es, this message translates to:
  /// **'Sudoku'**
  String get moodChoiceSudokuTitle;

  /// No description provided for @moodChoiceSudokuSubtitle.
  ///
  /// In es, this message translates to:
  /// **'un puzzle pequeño y calmado'**
  String get moodChoiceSudokuSubtitle;

  /// No description provided for @chatInputHint.
  ///
  /// In es, this message translates to:
  /// **'Comparte lo que tienes en mente...'**
  String get chatInputHint;

  /// No description provided for @chatEmptyStateMessage.
  ///
  /// In es, this message translates to:
  /// **'Hola, soy Luna 💜\nCuéntame cómo te sientes.'**
  String get chatEmptyStateMessage;

  /// No description provided for @chatTypingLabel.
  ///
  /// In es, this message translates to:
  /// **'Luna está escribiendo'**
  String get chatTypingLabel;

  /// No description provided for @chatSessionEndGladMessage.
  ///
  /// In es, this message translates to:
  /// **'Me alegra que te hayas tomado un momento 💜'**
  String get chatSessionEndGladMessage;

  /// No description provided for @chatSessionEndSavedMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta sesión se guardó en tu diario.'**
  String get chatSessionEndSavedMessage;

  /// No description provided for @chatBackToHomeButton.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio'**
  String get chatBackToHomeButton;

  /// No description provided for @chatReportTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tiene de malo esta respuesta?'**
  String get chatReportTitle;

  /// No description provided for @chatReportReasonOffensive.
  ///
  /// In es, this message translates to:
  /// **'Ofensiva o dañina'**
  String get chatReportReasonOffensive;

  /// No description provided for @chatReportReasonInaccurate.
  ///
  /// In es, this message translates to:
  /// **'Inexacta o poco útil'**
  String get chatReportReasonInaccurate;

  /// No description provided for @chatReportReasonUncomfortable.
  ///
  /// In es, this message translates to:
  /// **'Me hizo sentir incómodo'**
  String get chatReportReasonUncomfortable;

  /// No description provided for @chatReportReasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get chatReportReasonOther;

  /// No description provided for @chatReportCommentHint.
  ///
  /// In es, this message translates to:
  /// **'¿Algo más que quieras contarnos? (opcional)'**
  String get chatReportCommentHint;

  /// No description provided for @chatReportSubmitButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar reporte'**
  String get chatReportSubmitButton;

  /// No description provided for @chatReportSuccessSnack.
  ///
  /// In es, this message translates to:
  /// **'Gracias, tu reporte fue enviado.'**
  String get chatReportSuccessSnack;

  /// No description provided for @chatReportErrorSnack.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal — inténtalo de nuevo.'**
  String get chatReportErrorSnack;

  /// No description provided for @sudokuHowToPlayTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo jugar'**
  String get sudokuHowToPlayTitle;

  /// No description provided for @sudokuHowToPlayMessage.
  ///
  /// In es, this message translates to:
  /// **'Llena cada fila, columna y cuadro 3x3 con los dígitos 1-9, sin repetir. Cambia a modo Candidato para anotar posibilidades, y activa el modo automático para que el juego limpie las notas por ti.'**
  String get sudokuHowToPlayMessage;

  /// No description provided for @sudokuGotIt.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get sudokuGotIt;

  /// No description provided for @sudokuNewGameMenuItem.
  ///
  /// In es, this message translates to:
  /// **'Nueva partida'**
  String get sudokuNewGameMenuItem;

  /// No description provided for @sudokuDifficultyEasy.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get sudokuDifficultyEasy;

  /// No description provided for @sudokuMistakesLabel.
  ///
  /// In es, this message translates to:
  /// **'Errores: {mistakes}/{max}'**
  String sudokuMistakesLabel(int mistakes, int max);

  /// No description provided for @sudokuPausedLabel.
  ///
  /// In es, this message translates to:
  /// **'en pausa'**
  String get sudokuPausedLabel;

  /// No description provided for @sudokuDoneButton.
  ///
  /// In es, this message translates to:
  /// **'listo'**
  String get sudokuDoneButton;

  /// No description provided for @sudokuOutcomeSuccessMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Lo lograste! 🌟'**
  String get sudokuOutcomeSuccessMessage;

  /// No description provided for @sudokuOutcomeFailMessage.
  ///
  /// In es, this message translates to:
  /// **'No pasa nada, algunos puzzles son difíciles 🌱'**
  String get sudokuOutcomeFailMessage;

  /// No description provided for @sudokuResultSaveFailedNotice.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar esta ronda en tu historial — no pasa nada, sigue jugando!'**
  String get sudokuResultSaveFailedNotice;

  /// No description provided for @sudokuGenerationFailedMessage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo armar un puzzle ahora.'**
  String get sudokuGenerationFailedMessage;

  /// No description provided for @sudokuOutcomeNewGameButton.
  ///
  /// In es, this message translates to:
  /// **'Nueva partida'**
  String get sudokuOutcomeNewGameButton;

  /// No description provided for @sudokuOutcomeBackButton.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get sudokuOutcomeBackButton;

  /// No description provided for @sudokuAutoCandidateModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Modo candidato automático'**
  String get sudokuAutoCandidateModeLabel;

  /// No description provided for @sudokuNormalModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get sudokuNormalModeLabel;

  /// No description provided for @sudokuCandidateModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Candidato'**
  String get sudokuCandidateModeLabel;

  /// No description provided for @drawTopBarTitle.
  ///
  /// In es, this message translates to:
  /// **'dibujo libre'**
  String get drawTopBarTitle;

  /// No description provided for @drawUndoButton.
  ///
  /// In es, this message translates to:
  /// **'deshacer'**
  String get drawUndoButton;

  /// No description provided for @drawClearButton.
  ///
  /// In es, this message translates to:
  /// **'limpiar'**
  String get drawClearButton;

  /// No description provided for @drawSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Dibujo guardado en tu perfil'**
  String get drawSavedSnack;

  /// No description provided for @drawSaveErrorSnack.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar tu dibujo — inténtalo en un momento.'**
  String get drawSaveErrorSnack;

  /// No description provided for @drawTalkToLunaLink.
  ///
  /// In es, this message translates to:
  /// **'¿quieres hablar con luna ahora?'**
  String get drawTalkToLunaLink;

  /// No description provided for @drawViewerTitle.
  ///
  /// In es, this message translates to:
  /// **'tu dibujo'**
  String get drawViewerTitle;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi perfil'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Amigo de Luna'**
  String get profileSubtitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Solo de visita como invitado'**
  String get profileGuestSubtitle;

  /// No description provided for @profileFallbackName.
  ///
  /// In es, this message translates to:
  /// **'Amigo'**
  String get profileFallbackName;

  /// No description provided for @profileQuotesEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las citas que guardes se quedan aquí, en este dispositivo.'**
  String get profileQuotesEmptySubtitle;

  /// No description provided for @profileSettingsSectionLabel.
  ///
  /// In es, this message translates to:
  /// **'AJUSTES'**
  String get profileSettingsSectionLabel;

  /// No description provided for @profileSettingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get profileSettingsAppearance;

  /// No description provided for @profileSettingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get profileSettingsLanguage;

  /// No description provided for @languageChangeFailedSnack.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cambiar el idioma — inténtalo de nuevo.'**
  String get languageChangeFailedSnack;

  /// No description provided for @profileJournalDataSectionLabel.
  ///
  /// In es, this message translates to:
  /// **'DATOS DEL DIARIO'**
  String get profileJournalDataSectionLabel;

  /// No description provided for @profileDeleteAllEntriesLabel.
  ///
  /// In es, this message translates to:
  /// **'Eliminar todas las entradas del diario'**
  String get profileDeleteAllEntriesLabel;

  /// No description provided for @profileAccountSectionLabel.
  ///
  /// In es, this message translates to:
  /// **'CUENTA'**
  String get profileAccountSectionLabel;

  /// No description provided for @profileDeleteAccountLabel.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get profileDeleteAccountLabel;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta de forma permanente?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'Esto elimina permanentemente tu cuenta y todo lo asociado — entradas del diario, citas, dibujos e historial de sudoku — de nuestros servidores y de este dispositivo. No se puede deshacer, y es distinto a eliminar solo tus entradas del diario.'**
  String get accountDeleteMessage;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteFailedSnack.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar tu cuenta — inténtalo de nuevo.'**
  String get accountDeleteFailedSnack;

  /// No description provided for @profileDrawingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis dibujos'**
  String get profileDrawingsTitle;

  /// No description provided for @profileDrawingsErrorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar tus dibujos ahora — vuelve en un rato.'**
  String get profileDrawingsErrorSubtitle;

  /// No description provided for @profileDrawingsEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu creatividad tiene un hogar aquí.'**
  String get profileDrawingsEmptySubtitle;

  /// No description provided for @profileDrawingDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Dibujo eliminado'**
  String get profileDrawingDeletedSnack;

  /// No description provided for @profileSudokuHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Sudoku'**
  String get profileSudokuHistoryTitle;

  /// No description provided for @profileSudokuHistoryErrorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar tu historial de Sudoku ahora — vuelve en un rato.'**
  String get profileSudokuHistoryErrorSubtitle;

  /// No description provided for @profileSudokuHistoryEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Juega una partida de Sudoku para ver tus resultados aquí'**
  String get profileSudokuHistoryEmptySubtitle;

  /// No description provided for @profileSudokuResultDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Resultado eliminado'**
  String get profileSudokuResultDeletedSnack;

  /// No description provided for @profileSudokuRelativeToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get profileSudokuRelativeToday;

  /// No description provided for @profileSudokuRelativeYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get profileSudokuRelativeYesterday;

  /// No description provided for @profileSudokuSolvedIt.
  ///
  /// In es, this message translates to:
  /// **'Lo resolvió'**
  String get profileSudokuSolvedIt;

  /// No description provided for @profileSudokuGaveItAGo.
  ///
  /// In es, this message translates to:
  /// **'Lo intentó'**
  String get profileSudokuGaveItAGo;

  /// No description provided for @profileSudokuRelativeDaysAgo.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, one{hace 1 día} other{hace {days} días}}'**
  String profileSudokuRelativeDaysAgo(int days);

  /// No description provided for @profileSudokuMistakesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 error} other{{count} errores}}'**
  String profileSudokuMistakesCount(int count);

  /// No description provided for @breathingHeaderLabel.
  ///
  /// In es, this message translates to:
  /// **'Respira con Luna'**
  String get breathingHeaderLabel;

  /// No description provided for @breathingPhaseIn.
  ///
  /// In es, this message translates to:
  /// **'Inhala'**
  String get breathingPhaseIn;

  /// No description provided for @breathingPhaseOut.
  ///
  /// In es, this message translates to:
  /// **'Exhala'**
  String get breathingPhaseOut;

  /// No description provided for @breathingPhaseSecondsRemaining.
  ///
  /// In es, this message translates to:
  /// **'{seconds, plural, one{1 segundo} other{{seconds} segundos}}'**
  String breathingPhaseSecondsRemaining(int seconds);

  /// No description provided for @breathingConfigErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el ejercicio de respiración — intentémoslo de nuevo.'**
  String get breathingConfigErrorMessage;

  /// No description provided for @affirmationHeader.
  ///
  /// In es, this message translates to:
  /// **'Una palabra de Luna 💙'**
  String get affirmationHeader;

  /// No description provided for @affirmationSubheader.
  ///
  /// In es, this message translates to:
  /// **'Una tarjeta personalizada solo para ti'**
  String get affirmationSubheader;

  /// No description provided for @affirmationSignature.
  ///
  /// In es, this message translates to:
  /// **'— Luna 🌿'**
  String get affirmationSignature;

  /// No description provided for @affirmationNextCardButton.
  ///
  /// In es, this message translates to:
  /// **'Siguiente tarjeta ↻'**
  String get affirmationNextCardButton;

  /// No description provided for @affirmationPrimaryStartBreathing.
  ///
  /// In es, this message translates to:
  /// **'Empezar a respirar'**
  String get affirmationPrimaryStartBreathing;

  /// No description provided for @affirmationPrimaryStartDrawing.
  ///
  /// In es, this message translates to:
  /// **'Empezar a dibujar'**
  String get affirmationPrimaryStartDrawing;

  /// No description provided for @affirmationPrimaryPlaySudoku.
  ///
  /// In es, this message translates to:
  /// **'Jugar Sudoku'**
  String get affirmationPrimaryPlaySudoku;

  /// No description provided for @lunaCheckInTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te sientes un poco más ligero?'**
  String get lunaCheckInTitle;

  /// No description provided for @lunaCheckInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Estoy aquí si quieres hablar más.'**
  String get lunaCheckInSubtitle;

  /// No description provided for @lunaCheckInDismiss.
  ///
  /// In es, this message translates to:
  /// **'Por ahora estoy bien'**
  String get lunaCheckInDismiss;

  /// No description provided for @streakCelebrationKeepGoingButton.
  ///
  /// In es, this message translates to:
  /// **'seguir'**
  String get streakCelebrationKeepGoingButton;

  /// No description provided for @chatSendFailedMessages0.
  ///
  /// In es, this message translates to:
  /// **'Luna no puede responder ahora. ¿Lo intentamos en un minuto?'**
  String get chatSendFailedMessages0;

  /// No description provided for @chatSendFailedMessages1.
  ///
  /// In es, this message translates to:
  /// **'Algo se interpuso y Luna no pudo responder. Otro intento en un minuto podría funcionar 🌙'**
  String get chatSendFailedMessages1;

  /// No description provided for @chatSendFailedMessages2.
  ///
  /// In es, this message translates to:
  /// **'Ese mensaje no se envió. ¿Lo intentas de nuevo en un minuto?'**
  String get chatSendFailedMessages2;

  /// No description provided for @chatSendFailedMessages3.
  ///
  /// In es, this message translates to:
  /// **'Luna tiene problemas para responder ahora. Inténtalo en breve.'**
  String get chatSendFailedMessages3;

  /// No description provided for @chatSendFailedMessages4.
  ///
  /// In es, this message translates to:
  /// **'No hubo respuesta ahora. Espera un momento e inténtalo de nuevo 💜'**
  String get chatSendFailedMessages4;

  /// No description provided for @streakCelebrationAffirmations0.
  ///
  /// In es, this message translates to:
  /// **'Toda una semana cuidándote. Luna lo notó 🌸'**
  String get streakCelebrationAffirmations0;

  /// No description provided for @streakCelebrationAffirmations1.
  ///
  /// In es, this message translates to:
  /// **'Siete días eligiéndote, un pensamiento a la vez.'**
  String get streakCelebrationAffirmations1;

  /// No description provided for @streakCelebrationAffirmations2.
  ///
  /// In es, this message translates to:
  /// **'Seguiste volviendo — ese es el secreto, en realidad.'**
  String get streakCelebrationAffirmations2;

  /// No description provided for @streakCelebrationAffirmations3.
  ///
  /// In es, this message translates to:
  /// **'Luna se alegra de que sigas aquí, día tras día.'**
  String get streakCelebrationAffirmations3;

  /// No description provided for @streakCelebrationAffirmations4.
  ///
  /// In es, this message translates to:
  /// **'Así se ve cuidarte. Sigue así.'**
  String get streakCelebrationAffirmations4;

  /// No description provided for @streakCelebrationAffirmations5.
  ///
  /// In es, this message translates to:
  /// **'Una semana completa, con calma y honestidad. Vale la pena celebrarlo.'**
  String get streakCelebrationAffirmations5;

  /// No description provided for @streakCelebrationNextMilestone.
  ///
  /// In es, this message translates to:
  /// **'{days} días hasta tu próximo hito'**
  String streakCelebrationNextMilestone(int days);

  /// No description provided for @streakCelebrationAllMilestonesReached.
  ///
  /// In es, this message translates to:
  /// **'Alcanzaste todos los hitos — ¡increíble!'**
  String get streakCelebrationAllMilestonesReached;

  /// No description provided for @streakCelebrationEyebrowLabel.
  ///
  /// In es, this message translates to:
  /// **'Días de racha'**
  String get streakCelebrationEyebrowLabel;

  /// No description provided for @streakCelebrationProgressSemanticLabel.
  ///
  /// In es, this message translates to:
  /// **'Progreso hacia tu próximo hito'**
  String get streakCelebrationProgressSemanticLabel;

  /// No description provided for @streakGrowthStageSeedLabel.
  ///
  /// In es, this message translates to:
  /// **'Semilla 🌱'**
  String get streakGrowthStageSeedLabel;

  /// No description provided for @streakGrowthStageSproutLabel.
  ///
  /// In es, this message translates to:
  /// **'Brote 🌿'**
  String get streakGrowthStageSproutLabel;

  /// No description provided for @streakGrowthStagePlantLabel.
  ///
  /// In es, this message translates to:
  /// **'Creciendo 🪴'**
  String get streakGrowthStagePlantLabel;

  /// No description provided for @streakGrowthStageBlossomLabel.
  ///
  /// In es, this message translates to:
  /// **'Flor 🌺'**
  String get streakGrowthStageBlossomLabel;

  /// No description provided for @streakGrowthStageBloomingLabel.
  ///
  /// In es, this message translates to:
  /// **'En flor 🌸'**
  String get streakGrowthStageBloomingLabel;

  /// No description provided for @authSuccessTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Ya estás dentro!'**
  String get authSuccessTitle;

  /// No description provided for @authSuccessMessage.
  ///
  /// In es, this message translates to:
  /// **'Luna se alegra de que estés aquí.'**
  String get authSuccessMessage;

  /// No description provided for @startupErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Hmm, algo nos interrumpió mientras preparábamos todo.'**
  String get startupErrorMessage;

  /// No description provided for @startupErrorSubtext.
  ///
  /// In es, this message translates to:
  /// **'Inténtalo de nuevo en un momento.'**
  String get startupErrorSubtext;

  /// No description provided for @startupErrorRetry.
  ///
  /// In es, this message translates to:
  /// **'Intentar de nuevo'**
  String get startupErrorRetry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
