// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appName => 'EthioAlert';

  @override
  String get tagline => 'Odeeffannoo balaa, yeroo barbaachisu.';

  @override
  String get navAlerts => 'Akeekkachiisa';

  @override
  String get navMap => 'Kaartaa';

  @override
  String get navHelp => 'Gargaarsa';

  @override
  String get navProfile => 'Ibsa';

  @override
  String get sos => 'SOS';

  @override
  String get currentAlerts => 'Akeekkachiisa ammaa';

  @override
  String get alertsSubtitle =>
      'Odeeffannoo ofishalaa bakka galmaa\'an keessaniif';

  @override
  String get unableToLoadAlerts =>
      'Akeekkachiisa fe\'uu hin dandeenye. Qunnamtii keessan mirkaneessaa.';

  @override
  String get playVoiceWarning => 'Akeekkachiisa sagalee taphachiisi';

  @override
  String get alertDetails => 'Bal\'ina akeekkachiisaa';

  @override
  String get viewEmergencyTips => 'Gorsa balaa ilaali';

  @override
  String get loginTitle => 'Seeni';

  @override
  String get phoneLabel => 'Lakkoofsa bilbilaa';

  @override
  String get continueAction => 'Itti fufi';

  @override
  String get createAccount => 'Haaraa dhaa? Akkaawuntii uumi';

  @override
  String get alreadyHaveAccount => 'Akkaawuntii qabdaa? Seeni';

  @override
  String get registerTitle => 'Akkaawuntii uumi';

  @override
  String get verifyOtp => 'Koodii mirkaneessi';

  @override
  String get otpHint => 'Koodii digirii 6 galchi';

  @override
  String get verify => 'Mirkaneessi';

  @override
  String get profile => 'Ibsa';

  @override
  String get settings => 'Qindaa\'ina';

  @override
  String get language => 'Afaan';

  @override
  String get about => 'Waa\'ee EthioAlert';

  @override
  String get logOut => 'Ba\'i';

  @override
  String get loading => 'Fe\'aa jira…';

  @override
  String get memberFallback => 'Miseensa EthioAlert';

  @override
  String get lowDataMode => 'Haala daataa gadi aanaa';

  @override
  String get lowDataModeSubtitle =>
      'Ilaalcha barreeffamaa fayyadami, suuraa kaartaa dhaabi.';

  @override
  String get emergencyAlerts => 'Akeekkachiisa balaa';

  @override
  String get emergencyAlertsSubtitle =>
      'Akeekkachiisni cimaa yeroo hundaa dursa kennama.';

  @override
  String get languageSelected => 'Filatameera';

  @override
  String get languagePackNote => 'Afaan app fi akeekkachiisa sagaleef filadhu.';

  @override
  String get langEnglish => 'English';

  @override
  String get langAmharic => 'አማርኛ (Amharic)';

  @override
  String get langOromo => 'Afaan Oromo';

  @override
  String get langTigrinya => 'ትግርኛ (Tigrinya)';

  @override
  String get langSomali => 'Soomaali (Somali)';

  @override
  String get nearbyHelp => 'Gargaarsa dhihoo';

  @override
  String get reportIncident => 'Taatee gabaasi';

  @override
  String get reportHelpText =>
      'Gabaasni keessan deebii kennitoota haala akka hubatan gargaara.';

  @override
  String get whatHappened => 'Maal ta\'e?';

  @override
  String get submitAnonymously => 'Maqaa malee galchi';

  @override
  String get submitReport => 'Gabaasa galchi';

  @override
  String get submitting => 'Galchaa jira…';

  @override
  String get emergencySos => 'SOS hatattamaa';

  @override
  String get messageOptional => 'Ergaa (filannoo)';

  @override
  String get sending => 'Ergaa jira';

  @override
  String get iAmSafe => 'Nageenyaan jirtu galmaa\'eera.';

  @override
  String get safeCheckIn => 'Nageenyaan jira — galmaa\'i';

  @override
  String get offlineGuide => 'Qajeelfama balaa offline';

  @override
  String get notifications => 'Beeksisa';

  @override
  String get aboutMessage =>
      'EthioAlert hawaasa Itoophiyaa keessatti odeeffannoo balaa yeroo isaa fi argamuu danda\'u kenna. Yeroo hundaa qajeelfama deebii kennitoota naannoo eegaa.';

  @override
  String get emergencyTips => 'Gorsa balaa';

  @override
  String get onboardingTitle => 'Qophaa\'aa. Walqunnamtii. Nageenya.';

  @override
  String get onboardingMessage =>
      'Akeekkachiisa amanamaa fudhadhu, gargaarsa dhihoo argadhu, yeroo balaatti maatii kee waliin wal qunnami.';

  @override
  String get mapLowData =>
      'Haalli daataa gadi aanaa banameera. Kaartaan dhaabateera.';

  @override
  String get turnOff => 'Cufi';

  @override
  String get noAlertsPlace =>
      'Bakka galmaa\'an keessaniif akeekkachiisni balaa hin jiru.';

  @override
  String get emergencyAlarm => 'Alaarmi balaa! Alaarmi balaa!';

  @override
  String get alarmRepeat => 'Alaarmi! Alaarmi!';

  @override
  String get voiceCriticalPrefix => 'Balaa EthioAlert cimaa';

  @override
  String voiceWarningPrefix(String severity) {
    return 'Akeekkachiisa EthioAlert $severity';
  }

  @override
  String forPlace(String place) {
    return ' ${place}f';
  }

  @override
  String get national => 'Biyyaalessa';

  @override
  String get targetedArea => 'Naannoo filatame';

  @override
  String get stayAlert => 'Of eeggannoo qabaadhu';
}
