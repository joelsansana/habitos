// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Hábitos';

  @override
  String get homeTab => 'Início';

  @override
  String get calendarTab => 'Calendário';

  @override
  String get readingsTab => 'Devocional';

  @override
  String get nfpTab => 'PNF';

  @override
  String get profileTab => 'Perfil';

  @override
  String get saintTab => 'Santo';

  @override
  String get lectioTab => 'Lectio';

  @override
  String get habitsTitle => 'Hábitos';

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get readingsTitle => 'Devocional';

  @override
  String get welcomeHeadline => 'Hábitos';

  @override
  String get welcomeTagline => 'Grow in faith, one day at a time';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsMorningPrayer => 'Lembrete de Oração da Manhã';

  @override
  String get settingsEveningPrayer => 'Lembrete de Oração da Noite';

  @override
  String get settingsRosary => 'Lembrete do Rosário';

  @override
  String get settingsDailyReadings => 'Lembrete de Leituras Diárias';

  @override
  String get settingsDisabled => 'Desativado';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsSyncData => 'Sincronizar dados';

  @override
  String get settingsSyncDataSubtitle => 'Guardar na cloud';

  @override
  String get settingsSignIn => 'Iniciar sessão';

  @override
  String get settingsSignInSubtitle => 'Google ou email';

  @override
  String get settingsInDevelopment => 'Em desenvolvimento...';

  @override
  String get homeLiturgicalTime => 'Tempo Litúrgico';

  @override
  String get homeHabitsToday => 'Hábitos de Hoje';

  @override
  String get homeSaintOfDay => 'Santo do Dia';

  @override
  String homeSaintFeast(String feastDay) {
    return 'Festividade: $feastDay';
  }

  @override
  String get homeSaintLoadError => 'Não foi possível carregar';

  @override
  String get homeSaintNoData => 'Dados não disponíveis';

  @override
  String get homeRetry => 'Tentar novamente';

  @override
  String homeReminderConfigured(String time) {
    return 'Lembrete configurado para $time';
  }

  @override
  String homeReminderTitle(String habit) {
    return 'Lembrete: $habit';
  }

  @override
  String homeReminderBody(String time) {
    return 'Lembrete diário às $time';
  }

  @override
  String get homeReminderSet => 'Confirmar';

  @override
  String get homeReminderCancel => 'Cancelar';

  @override
  String homeStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get seasonAdvent => 'Advento';

  @override
  String get seasonLent => 'Quaresma';

  @override
  String get seasonEaster => 'Páscoa';

  @override
  String get seasonOrdinary => 'Tempo Comum';

  @override
  String get seasonAdventColor => 'Roxo';

  @override
  String get seasonLentColor => 'Roxo/Marrom';

  @override
  String get seasonEasterColor => 'Dourado/Branco';

  @override
  String get seasonOrdinaryColor => 'Verde';

  @override
  String get nfpCycleTab => 'Ciclo';

  @override
  String get nfpPeriod => 'Período';

  @override
  String get nfpFirstDayOfPeriod => 'Primeiro dia do período?';

  @override
  String get nfpBasalTemp => 'Temperatura Basal';

  @override
  String get nfpCervicalMucus => 'Muco Cervical';

  @override
  String get nfpMood => 'Humor';

  @override
  String get nfpSymptoms => 'Sintomas';

  @override
  String get nfpPredictedOvulation => 'Ovulação prevista';

  @override
  String get nfpNextPeriod => 'Próximo período';

  @override
  String get nfpPreviousCycles => 'Ciclos Anteriores';

  @override
  String get nfpInDevelopment => 'Em desenvolvimento...';

  @override
  String get readingsRosaryContent =>
      'Conteúdo completo do Rosário...\n\n(em desenvolvimento)';

  @override
  String get close => 'Fechar';

  @override
  String readingsStationX(String stationNumber) {
    return 'Estação $stationNumber';
  }

  @override
  String get readingsTapToMeditate => 'Tap para meditar';

  @override
  String get readingsFirstReading => 'Primeira Leitura';

  @override
  String get readingsResponsorialPsalm => 'Salmo Responsorial';

  @override
  String get readingsGospel => 'Evangelho';

  @override
  String get loading => 'A carregar...';

  @override
  String get error => 'Ocorreu um erro.';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get today => 'Hoje';

  @override
  String get add => 'Adicionar';

  @override
  String get profileHabitsCount => 'Hábitos';

  @override
  String get profileStreakDays => 'Dias Seguidos';

  @override
  String get profileTotalDays => 'Total Dias';

  @override
  String profileMemberSince(String month, int year) {
    return 'Membro desde $month $year';
  }

  @override
  String get profileSubscription => 'Subscrição';

  @override
  String get profileFreePlan => 'Plano Gratuito';

  @override
  String get profileFamily => 'Família';

  @override
  String get profileHelpSupport => 'Ajuda e Suporte';

  @override
  String get profileAbout => 'Sobre';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsHelp => 'Ajuda';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get settingsAppBlurb =>
      'Hábitos católicos para crescer na fé, um dia de cada vez.';

  @override
  String get settingsUserManual => 'Manual do utilizador';

  @override
  String get settingsUserManualSubtitle => 'USER.md no repositório';

  @override
  String get settingsRepo => 'Repositório';

  @override
  String get settingsRepoSubtitle => 'github.com/joelsansana/habitos';

  @override
  String get settingsUserManualSnack =>
      'Veja USER.md no repositório do projecto.';

  @override
  String get settingsRepoSnack => 'Veja o repositório no GitHub.';

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get notificationsEnabled => 'Ativar Notificações';

  @override
  String get notificationsEnabledDesc => 'Receba lembretes e atualizações';

  @override
  String get notificationsDailyReminder => 'Lembrete Diário';

  @override
  String get notificationsDailyReminderEnabled => 'Lembrete Diário';

  @override
  String get notificationsDailyReminderDesc =>
      'Receba um lembrete diário para os seus hábitos';

  @override
  String get notificationsDailyReminderTime => 'Hora do Lembrete';

  @override
  String get notificationsTypes => 'Tipos de Notificação';

  @override
  String get notificationsHabitReminders => 'Lembretes de Hábitos';

  @override
  String get notificationsHabitRemindersDesc =>
      'Notificações sobre os seus hábitos';

  @override
  String get notificationsNfpReminders => 'Lembretes de PNF';

  @override
  String get notificationsNfpRemindersDesc =>
      'Lembretes para registar sintomas';

  @override
  String get notificationsInfoNote =>
      'As notificações push requerem configuração adicional do Firebase Cloud Messaging.';

  @override
  String get notificationsLiturgy => 'Notificações litúrgicas';

  @override
  String get notificationsMassTime => 'Hora da Missa';

  @override
  String get notificationsMassTimeDesc =>
      'Receber lembrete antes da Missa do dia';

  @override
  String get notificationsMassSchedule => 'Horário da Missa';

  @override
  String get notificationsMassScheduleEmpty => 'Sem horários configurados';

  @override
  String get notificationsMassScheduleEmptyTitle =>
      'Nenhum horário de Missa configurado. Toque em \"Adicionar\" para começar.';

  @override
  String get notificationsMassScheduleEmptyHint =>
      'Dica: peça à sua paróquia os horários habituais (incluindo a Vigília do Sábado e as missas de domingo).';

  @override
  String get notificationsSantoDoDia => 'Santo do Dia';

  @override
  String get notificationsSantoDoDiaDesc =>
      'Lembrete do santo celebrado no dia';

  @override
  String get notificationsAngelus => 'Angelus (6h, 12h, 18h)';

  @override
  String get notificationsAngelusDesc =>
      'Três toques ao dia para a oração do Anjo';

  @override
  String get notificationsOfficeHours => 'Horas litúrgicas (Ofício)';

  @override
  String get notificationsOfficeHoursDesc =>
      'Lauds, Tertia, Sexta, Nona, Vésperas';

  @override
  String get notificationsQuietHours => 'Horário de silêncio';

  @override
  String get notificationsQuietHoursDisabled =>
      'Desativado (sem horário de silêncio)';

  @override
  String notificationsQuietHoursActive(String start, String end) {
    return 'Silêncio entre $start e $end';
  }

  @override
  String get notificationsAddSchedule => 'Adicionar horário';

  @override
  String get notificationsDone => 'Concluído';

  @override
  String get notificationsEditMassSchedule => 'Editar horário de Missa';

  @override
  String get notificationsDayOfWeek => 'Dia da semana';

  @override
  String get notificationsTime => 'Hora';

  @override
  String get notificationsLabel => 'Etiqueta';

  @override
  String get notificationsLabelHelper =>
      'Ex: \"Missa da manhã\", \"Vigília do Sábado\", \"Missa dominical\"';

  @override
  String get notificationsDefaultMassLabel => 'Missa';

  @override
  String get lectioTitle => 'Lectio Divina';

  @override
  String get lectioLectio => 'Lectio — Leitura';

  @override
  String get lectioLectioDesc => 'Leia lentamente o texto sagrado';

  @override
  String get lectioMeditatio => 'Meditatio — Meditação';

  @override
  String get lectioMeditatioDesc => 'Reflicta sobre o que Deus lhe diz';

  @override
  String get lectioOratio => 'Oratio — Oração';

  @override
  String get lectioOratioDesc => 'Responda a Deus em oração';

  @override
  String get lectioContemplatio => 'Contemplatio — Contemplação';

  @override
  String get lectioContemplatioDesc => 'Descanse na presença de Deus';

  @override
  String get lectioStageReflection => 'Para Reflexão';

  @override
  String get lectioStagePrayer => 'Momento de Oração';

  @override
  String get lectioStageInteriorize => 'Para Interiorizar';

  @override
  String get lectioOratioPrompt => 'Escreva a sua resposta a Deus:';

  @override
  String get lectioOratioHint =>
      'Deixe aqui os seus pensamentos, agradecimentos ou pedidos...';

  @override
  String get lectioClosing =>
      'Que esta Lectio Divina vos aproxime de Deus.\n\nGuarde no coração a palavra ou frase que mais o tocou.';

  @override
  String saintScreenLoadError(String error) {
    return 'Erro: $error';
  }

  @override
  String get calendarLegendFeast => ' Festividade  ';

  @override
  String get calendarLegendHolyDay => ' Dia Santo  ';

  @override
  String get calendarLegendFullAbstinence => ' Abstenção Total  ';

  @override
  String get calendarLegendPartialAbstinence => ' Abstenção Parcial  ';

  @override
  String get calendarLegendFasting => 'Jejum';
}
