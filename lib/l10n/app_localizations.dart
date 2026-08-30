import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// O título principal da aplicação
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get appTitle;

  /// No description provided for @homeTab.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get homeTab;

  /// No description provided for @calendarTab.
  ///
  /// In pt, this message translates to:
  /// **'Calendário'**
  String get calendarTab;

  /// No description provided for @readingsTab.
  ///
  /// In pt, this message translates to:
  /// **'Devocional'**
  String get readingsTab;

  /// No description provided for @nfpTab.
  ///
  /// In pt, this message translates to:
  /// **'PNF'**
  String get nfpTab;

  /// No description provided for @profileTab.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get profileTab;

  /// No description provided for @saintTab.
  ///
  /// In pt, this message translates to:
  /// **'Santo'**
  String get saintTab;

  /// No description provided for @lectioTab.
  ///
  /// In pt, this message translates to:
  /// **'Lectio'**
  String get lectioTab;

  /// No description provided for @habitsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get habitsTitle;

  /// No description provided for @calendarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calendário'**
  String get calendarTitle;

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @readingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Devocional'**
  String get readingsTitle;

  /// No description provided for @welcomeHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get welcomeHeadline;

  /// No description provided for @welcomeTagline.
  ///
  /// In pt, this message translates to:
  /// **'Grow in faith, one day at a time'**
  String get welcomeTagline;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In pt, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @settingsNotifications.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get settingsNotifications;

  /// No description provided for @settingsMorningPrayer.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de Oração da Manhã'**
  String get settingsMorningPrayer;

  /// No description provided for @settingsEveningPrayer.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de Oração da Noite'**
  String get settingsEveningPrayer;

  /// No description provided for @settingsRosary.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete do Rosário'**
  String get settingsRosary;

  /// No description provided for @settingsDailyReadings.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete de Leituras Diárias'**
  String get settingsDailyReadings;

  /// No description provided for @settingsDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Desativado'**
  String get settingsDisabled;

  /// No description provided for @settingsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsAccount;

  /// No description provided for @settingsSyncData.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar dados'**
  String get settingsSyncData;

  /// No description provided for @settingsSyncDataSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Guardar na cloud'**
  String get settingsSyncDataSubtitle;

  /// No description provided for @settingsSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar sessão'**
  String get settingsSignIn;

  /// No description provided for @settingsSignInSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Google ou email'**
  String get settingsSignInSubtitle;

  /// No description provided for @settingsInDevelopment.
  ///
  /// In pt, this message translates to:
  /// **'Em desenvolvimento...'**
  String get settingsInDevelopment;

  /// No description provided for @homeLiturgicalTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo Litúrgico'**
  String get homeLiturgicalTime;

  /// No description provided for @homeHabitsToday.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos de Hoje'**
  String get homeHabitsToday;

  /// No description provided for @homeSaintOfDay.
  ///
  /// In pt, this message translates to:
  /// **'Santo do Dia'**
  String get homeSaintOfDay;

  /// No description provided for @homeSaintFeast.
  ///
  /// In pt, this message translates to:
  /// **'Festividade: {feastDay}'**
  String homeSaintFeast(String feastDay);

  /// No description provided for @homeSaintLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar'**
  String get homeSaintLoadError;

  /// No description provided for @homeSaintNoData.
  ///
  /// In pt, this message translates to:
  /// **'Dados não disponíveis'**
  String get homeSaintNoData;

  /// No description provided for @homeRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get homeRetry;

  /// No description provided for @homeReminderConfigured.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete configurado para {time}'**
  String homeReminderConfigured(String time);

  /// No description provided for @homeReminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete: {habit}'**
  String homeReminderTitle(String habit);

  /// No description provided for @homeReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário às {time}'**
  String homeReminderBody(String time);

  /// No description provided for @homeReminderSet.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get homeReminderSet;

  /// No description provided for @homeReminderCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get homeReminderCancel;

  /// No description provided for @homeStreakDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String homeStreakDays(int count);

  /// No description provided for @seasonAdvent.
  ///
  /// In pt, this message translates to:
  /// **'Advento'**
  String get seasonAdvent;

  /// No description provided for @seasonLent.
  ///
  /// In pt, this message translates to:
  /// **'Quaresma'**
  String get seasonLent;

  /// No description provided for @seasonEaster.
  ///
  /// In pt, this message translates to:
  /// **'Páscoa'**
  String get seasonEaster;

  /// No description provided for @seasonOrdinary.
  ///
  /// In pt, this message translates to:
  /// **'Tempo Comum'**
  String get seasonOrdinary;

  /// No description provided for @seasonAdventColor.
  ///
  /// In pt, this message translates to:
  /// **'Roxo'**
  String get seasonAdventColor;

  /// No description provided for @seasonLentColor.
  ///
  /// In pt, this message translates to:
  /// **'Roxo/Marrom'**
  String get seasonLentColor;

  /// No description provided for @seasonEasterColor.
  ///
  /// In pt, this message translates to:
  /// **'Dourado/Branco'**
  String get seasonEasterColor;

  /// No description provided for @seasonOrdinaryColor.
  ///
  /// In pt, this message translates to:
  /// **'Verde'**
  String get seasonOrdinaryColor;

  /// No description provided for @nfpCycleTab.
  ///
  /// In pt, this message translates to:
  /// **'Ciclo'**
  String get nfpCycleTab;

  /// No description provided for @nfpPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Período'**
  String get nfpPeriod;

  /// No description provided for @nfpFirstDayOfPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro dia do período?'**
  String get nfpFirstDayOfPeriod;

  /// No description provided for @nfpBasalTemp.
  ///
  /// In pt, this message translates to:
  /// **'Temperatura Basal'**
  String get nfpBasalTemp;

  /// No description provided for @nfpCervicalMucus.
  ///
  /// In pt, this message translates to:
  /// **'Muco Cervical'**
  String get nfpCervicalMucus;

  /// No description provided for @nfpMood.
  ///
  /// In pt, this message translates to:
  /// **'Humor'**
  String get nfpMood;

  /// No description provided for @nfpSymptoms.
  ///
  /// In pt, this message translates to:
  /// **'Sintomas'**
  String get nfpSymptoms;

  /// No description provided for @nfpPredictedOvulation.
  ///
  /// In pt, this message translates to:
  /// **'Ovulação prevista'**
  String get nfpPredictedOvulation;

  /// No description provided for @nfpNextPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Próximo período'**
  String get nfpNextPeriod;

  /// No description provided for @nfpPreviousCycles.
  ///
  /// In pt, this message translates to:
  /// **'Ciclos Anteriores'**
  String get nfpPreviousCycles;

  /// No description provided for @nfpInDevelopment.
  ///
  /// In pt, this message translates to:
  /// **'Em desenvolvimento...'**
  String get nfpInDevelopment;

  /// No description provided for @readingsRosaryContent.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo completo do Rosário...\n\n(em desenvolvimento)'**
  String get readingsRosaryContent;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @readingsStationX.
  ///
  /// In pt, this message translates to:
  /// **'Estação {stationNumber}'**
  String readingsStationX(String stationNumber);

  /// No description provided for @readingsTapToMeditate.
  ///
  /// In pt, this message translates to:
  /// **'Tap para meditar'**
  String get readingsTapToMeditate;

  /// No description provided for @readingsFirstReading.
  ///
  /// In pt, this message translates to:
  /// **'Primeira Leitura'**
  String get readingsFirstReading;

  /// No description provided for @readingsResponsorialPsalm.
  ///
  /// In pt, this message translates to:
  /// **'Salmo Responsorial'**
  String get readingsResponsorialPsalm;

  /// No description provided for @readingsGospel.
  ///
  /// In pt, this message translates to:
  /// **'Evangelho'**
  String get readingsGospel;

  /// No description provided for @loading.
  ///
  /// In pt, this message translates to:
  /// **'A carregar...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro.'**
  String get error;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get today;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @profileHabitsCount.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get profileHabitsCount;

  /// No description provided for @profileStreakDays.
  ///
  /// In pt, this message translates to:
  /// **'Dias Seguidos'**
  String get profileStreakDays;

  /// No description provided for @profileTotalDays.
  ///
  /// In pt, this message translates to:
  /// **'Total Dias'**
  String get profileTotalDays;

  /// No description provided for @profileMemberSince.
  ///
  /// In pt, this message translates to:
  /// **'Membro desde {month} {year}'**
  String profileMemberSince(String month, int year);

  /// No description provided for @profileSubscription.
  ///
  /// In pt, this message translates to:
  /// **'Subscrição'**
  String get profileSubscription;

  /// No description provided for @profileFreePlan.
  ///
  /// In pt, this message translates to:
  /// **'Plano Gratuito'**
  String get profileFreePlan;

  /// No description provided for @profileFamily.
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get profileFamily;

  /// No description provided for @profileHelpSupport.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda e Suporte'**
  String get profileHelpSupport;

  /// No description provided for @profileAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get profileAbout;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Definições'**
  String get settingsTitle;

  /// No description provided for @settingsAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settingsAbout;

  /// No description provided for @settingsHelp.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get settingsHelp;

  /// No description provided for @settingsVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get settingsVersion;

  /// No description provided for @settingsAppBlurb.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos católicos para crescer na fé, um dia de cada vez.'**
  String get settingsAppBlurb;

  /// No description provided for @settingsUserManual.
  ///
  /// In pt, this message translates to:
  /// **'Manual do utilizador'**
  String get settingsUserManual;

  /// No description provided for @settingsUserManualSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'USER.md no repositório'**
  String get settingsUserManualSubtitle;

  /// No description provided for @settingsRepo.
  ///
  /// In pt, this message translates to:
  /// **'Repositório'**
  String get settingsRepo;

  /// No description provided for @settingsRepoSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'github.com/joelsansana/habitos'**
  String get settingsRepoSubtitle;

  /// No description provided for @settingsUserManualSnack.
  ///
  /// In pt, this message translates to:
  /// **'Veja USER.md no repositório do projecto.'**
  String get settingsUserManualSnack;

  /// No description provided for @settingsRepoSnack.
  ///
  /// In pt, this message translates to:
  /// **'Veja o repositório no GitHub.'**
  String get settingsRepoSnack;

  /// No description provided for @notificationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notificationsTitle;

  /// No description provided for @notificationsEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Ativar Notificações'**
  String get notificationsEnabled;

  /// No description provided for @notificationsEnabledDesc.
  ///
  /// In pt, this message translates to:
  /// **'Receba lembretes e atualizações'**
  String get notificationsEnabledDesc;

  /// No description provided for @notificationsDailyReminder.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete Diário'**
  String get notificationsDailyReminder;

  /// No description provided for @notificationsDailyReminderEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete Diário'**
  String get notificationsDailyReminderEnabled;

  /// No description provided for @notificationsDailyReminderDesc.
  ///
  /// In pt, this message translates to:
  /// **'Receba um lembrete diário para os seus hábitos'**
  String get notificationsDailyReminderDesc;

  /// No description provided for @notificationsDailyReminderTime.
  ///
  /// In pt, this message translates to:
  /// **'Hora do Lembrete'**
  String get notificationsDailyReminderTime;

  /// No description provided for @notificationsTypes.
  ///
  /// In pt, this message translates to:
  /// **'Tipos de Notificação'**
  String get notificationsTypes;

  /// No description provided for @notificationsHabitReminders.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de Hábitos'**
  String get notificationsHabitReminders;

  /// No description provided for @notificationsHabitRemindersDesc.
  ///
  /// In pt, this message translates to:
  /// **'Notificações sobre os seus hábitos'**
  String get notificationsHabitRemindersDesc;

  /// No description provided for @notificationsNfpReminders.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de PNF'**
  String get notificationsNfpReminders;

  /// No description provided for @notificationsNfpRemindersDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes para registar sintomas'**
  String get notificationsNfpRemindersDesc;

  /// No description provided for @notificationsInfoNote.
  ///
  /// In pt, this message translates to:
  /// **'As notificações push requerem configuração adicional do Firebase Cloud Messaging.'**
  String get notificationsInfoNote;

  /// No description provided for @notificationsLiturgy.
  ///
  /// In pt, this message translates to:
  /// **'Notificações litúrgicas'**
  String get notificationsLiturgy;

  /// No description provided for @notificationsMassTime.
  ///
  /// In pt, this message translates to:
  /// **'Hora da Missa'**
  String get notificationsMassTime;

  /// No description provided for @notificationsMassTimeDesc.
  ///
  /// In pt, this message translates to:
  /// **'Receber lembrete antes da Missa do dia'**
  String get notificationsMassTimeDesc;

  /// No description provided for @notificationsMassSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Horário da Missa'**
  String get notificationsMassSchedule;

  /// No description provided for @notificationsMassScheduleEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem horários configurados'**
  String get notificationsMassScheduleEmpty;

  /// No description provided for @notificationsMassScheduleEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum horário de Missa configurado. Toque em \"Adicionar\" para começar.'**
  String get notificationsMassScheduleEmptyTitle;

  /// No description provided for @notificationsMassScheduleEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Dica: peça à sua paróquia os horários habituais (incluindo a Vigília do Sábado e as missas de domingo).'**
  String get notificationsMassScheduleEmptyHint;

  /// No description provided for @notificationsSantoDoDia.
  ///
  /// In pt, this message translates to:
  /// **'Santo do Dia'**
  String get notificationsSantoDoDia;

  /// No description provided for @notificationsSantoDoDiaDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete do santo celebrado no dia'**
  String get notificationsSantoDoDiaDesc;

  /// No description provided for @notificationsAngelus.
  ///
  /// In pt, this message translates to:
  /// **'Angelus (6h, 12h, 18h)'**
  String get notificationsAngelus;

  /// No description provided for @notificationsAngelusDesc.
  ///
  /// In pt, this message translates to:
  /// **'Três toques ao dia para a oração do Anjo'**
  String get notificationsAngelusDesc;

  /// No description provided for @notificationsOfficeHours.
  ///
  /// In pt, this message translates to:
  /// **'Horas litúrgicas (Ofício)'**
  String get notificationsOfficeHours;

  /// No description provided for @notificationsOfficeHoursDesc.
  ///
  /// In pt, this message translates to:
  /// **'Lauds, Tertia, Sexta, Nona, Vésperas'**
  String get notificationsOfficeHoursDesc;

  /// No description provided for @notificationsQuietHours.
  ///
  /// In pt, this message translates to:
  /// **'Horário de silêncio'**
  String get notificationsQuietHours;

  /// No description provided for @notificationsQuietHoursDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Desativado (sem horário de silêncio)'**
  String get notificationsQuietHoursDisabled;

  /// No description provided for @notificationsQuietHoursActive.
  ///
  /// In pt, this message translates to:
  /// **'Silêncio entre {start} e {end}'**
  String notificationsQuietHoursActive(String start, String end);

  /// No description provided for @notificationsAddSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar horário'**
  String get notificationsAddSchedule;

  /// No description provided for @notificationsDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get notificationsDone;

  /// No description provided for @notificationsEditMassSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Editar horário de Missa'**
  String get notificationsEditMassSchedule;

  /// No description provided for @notificationsDayOfWeek.
  ///
  /// In pt, this message translates to:
  /// **'Dia da semana'**
  String get notificationsDayOfWeek;

  /// No description provided for @notificationsTime.
  ///
  /// In pt, this message translates to:
  /// **'Hora'**
  String get notificationsTime;

  /// No description provided for @notificationsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Etiqueta'**
  String get notificationsLabel;

  /// No description provided for @notificationsLabelHelper.
  ///
  /// In pt, this message translates to:
  /// **'Ex: \"Missa da manhã\", \"Vigília do Sábado\", \"Missa dominical\"'**
  String get notificationsLabelHelper;

  /// No description provided for @notificationsDefaultMassLabel.
  ///
  /// In pt, this message translates to:
  /// **'Missa'**
  String get notificationsDefaultMassLabel;

  /// No description provided for @lectioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lectio Divina'**
  String get lectioTitle;

  /// No description provided for @lectioLectio.
  ///
  /// In pt, this message translates to:
  /// **'Lectio — Leitura'**
  String get lectioLectio;

  /// No description provided for @lectioLectioDesc.
  ///
  /// In pt, this message translates to:
  /// **'Leia lentamente o texto sagrado'**
  String get lectioLectioDesc;

  /// No description provided for @lectioMeditatio.
  ///
  /// In pt, this message translates to:
  /// **'Meditatio — Meditação'**
  String get lectioMeditatio;

  /// No description provided for @lectioMeditatioDesc.
  ///
  /// In pt, this message translates to:
  /// **'Reflicta sobre o que Deus lhe diz'**
  String get lectioMeditatioDesc;

  /// No description provided for @lectioOratio.
  ///
  /// In pt, this message translates to:
  /// **'Oratio — Oração'**
  String get lectioOratio;

  /// No description provided for @lectioOratioDesc.
  ///
  /// In pt, this message translates to:
  /// **'Responda a Deus em oração'**
  String get lectioOratioDesc;

  /// No description provided for @lectioContemplatio.
  ///
  /// In pt, this message translates to:
  /// **'Contemplatio — Contemplação'**
  String get lectioContemplatio;

  /// No description provided for @lectioContemplatioDesc.
  ///
  /// In pt, this message translates to:
  /// **'Descanse na presença de Deus'**
  String get lectioContemplatioDesc;

  /// No description provided for @lectioStageReflection.
  ///
  /// In pt, this message translates to:
  /// **'Para Reflexão'**
  String get lectioStageReflection;

  /// No description provided for @lectioStagePrayer.
  ///
  /// In pt, this message translates to:
  /// **'Momento de Oração'**
  String get lectioStagePrayer;

  /// No description provided for @lectioStageInteriorize.
  ///
  /// In pt, this message translates to:
  /// **'Para Interiorizar'**
  String get lectioStageInteriorize;

  /// No description provided for @lectioOratioPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Escreva a sua resposta a Deus:'**
  String get lectioOratioPrompt;

  /// No description provided for @lectioOratioHint.
  ///
  /// In pt, this message translates to:
  /// **'Deixe aqui os seus pensamentos, agradecimentos ou pedidos...'**
  String get lectioOratioHint;

  /// No description provided for @lectioClosing.
  ///
  /// In pt, this message translates to:
  /// **'Que esta Lectio Divina vos aproxime de Deus.\n\nGuarde no coração a palavra ou frase que mais o tocou.'**
  String get lectioClosing;

  /// No description provided for @saintScreenLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Erro: {error}'**
  String saintScreenLoadError(String error);

  /// No description provided for @calendarLegendFeast.
  ///
  /// In pt, this message translates to:
  /// **' Festividade  '**
  String get calendarLegendFeast;

  /// No description provided for @calendarLegendHolyDay.
  ///
  /// In pt, this message translates to:
  /// **' Dia Santo  '**
  String get calendarLegendHolyDay;

  /// No description provided for @calendarLegendFullAbstinence.
  ///
  /// In pt, this message translates to:
  /// **' Abstenção Total  '**
  String get calendarLegendFullAbstinence;

  /// No description provided for @calendarLegendPartialAbstinence.
  ///
  /// In pt, this message translates to:
  /// **' Abstenção Parcial  '**
  String get calendarLegendPartialAbstinence;

  /// No description provided for @calendarLegendFasting.
  ///
  /// In pt, this message translates to:
  /// **'Jejum'**
  String get calendarLegendFasting;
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
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
