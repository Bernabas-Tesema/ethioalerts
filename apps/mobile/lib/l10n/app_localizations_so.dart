// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appName => 'EthioAlert';

  @override
  String get tagline => 'Macluumaad degdeg ah, marka loo baahdo.';

  @override
  String get navAlerts => 'Digniinno';

  @override
  String get navMap => 'Khariidad';

  @override
  String get navHelp => 'Caawimo';

  @override
  String get navProfile => 'Profile';

  @override
  String get sos => 'SOS';

  @override
  String get currentAlerts => 'Digniinno hadda jira';

  @override
  String get alertsSubtitle => 'Wararka rasmiga ah ee meeshaadii diiwaangashan';

  @override
  String get unableToLoadAlerts =>
      'Digniinaha lama soo rarayn karo. Xiriirkaaga hubi.';

  @override
  String get playVoiceWarning => 'Ciyaar digniin cod ah';

  @override
  String get alertDetails => 'Faahfaahinta digriinta';

  @override
  String get viewEmergencyTips => 'Arag talooyinka degdegga';

  @override
  String get loginTitle => 'Gal';

  @override
  String get phoneLabel => 'Lambarka telefoonka';

  @override
  String get continueAction => 'Sii wad';

  @override
  String get createAccount => 'Cusub miyaad tahay? Akoon samee';

  @override
  String get alreadyHaveAccount => 'Akoon ma leedahay? Gal';

  @override
  String get registerTitle => 'Samee akoon';

  @override
  String get verifyOtp => 'Xaqiiji koodhka';

  @override
  String get otpHint => 'Geli koodhka 6-lambar';

  @override
  String get verify => 'Xaqiiji';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Dejinta';

  @override
  String get language => 'Luqad';

  @override
  String get about => 'Ku saabsan EthioAlert';

  @override
  String get logOut => 'Ka bax';

  @override
  String get loading => 'Waa la rarayaa…';

  @override
  String get memberFallback => 'Xubin EthioAlert';

  @override
  String get lowDataMode => 'Habka xogta hooseeya';

  @override
  String get lowDataModeSubtitle =>
      'Isticmaal aragtida qoraalka oo jooji sawirada khariidadda.';

  @override
  String get emergencyAlerts => 'Digniinno degdeg ah';

  @override
  String get emergencyAlertsSubtitle =>
      'Digniinaha muhimka ah had iyo jeer waa la mudnaanta siiyaa.';

  @override
  String get languageSelected => 'Waa la doortay';

  @override
  String get languagePackNote =>
      'Dooro luqadda aad doorbidaysid app-ka iyo digniinaha codka.';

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
  String get nearbyHelp => 'Caawimo dhow';

  @override
  String get reportIncident => 'Soo sheeg dhacdo';

  @override
  String get reportHelpText =>
      'Warbixintaadu waxay ka caawisaa jawaab-bixiyeyaasha inay fahmaan waxa dhacaya.';

  @override
  String get whatHappened => 'Maxaa dhacay?';

  @override
  String get submitAnonymously => 'Gudbi si qarsoodi ah';

  @override
  String get submitReport => 'Gudbi warbixin';

  @override
  String get submitting => 'Waa la gudbinayaa…';

  @override
  String get emergencySos => 'SOS degdeg ah';

  @override
  String get messageOptional => 'Fariin (ikhtiyaari)';

  @override
  String get sending => 'WAA LA DIRAYA';

  @override
  String get iAmSafe => 'Waad nabdoon tahay — waa la diiwaangeliyay.';

  @override
  String get safeCheckIn => 'Waan nabdoon ahay — isdiiwaangeli';

  @override
  String get offlineGuide => 'Hagaha degdegga offline';

  @override
  String get notifications => 'Ogeysiisyo';

  @override
  String get aboutMessage =>
      'EthioAlert wuxuu siiyaa bulshooyinka Itoobiya macluumaad degdeg ah oo la heli karo. Had iyo jeer raac tilmaamaha jawaab-bixiyeyaasha maxalliga ah ee la oggolaaday.';

  @override
  String get emergencyTips => 'Talooyinka degdegga';

  @override
  String get onboardingTitle => 'Diyaar. Isku xidhan. Badbaado.';

  @override
  String get onboardingMessage =>
      'Hel digniinno la aamini karo, hel caawimo dhow, oo la xiriir qoyskaaga marka ay jirto xaalad degdeg ah.';

  @override
  String get mapLowData =>
      'Habka xogta hooseeya waa shidan. Khariidadaha waa la joojiyay.';

  @override
  String get turnOff => 'Dami';

  @override
  String get noAlertsPlace =>
      'Meeshaadii diiwaangashan ma jiraan digniinno degdeg ah oo firfircoon.';

  @override
  String get emergencyAlarm => 'Alaabta degdegga! Alaabta degdegga!';

  @override
  String get alarmRepeat => 'Alaarm! Alaarm!';

  @override
  String get voiceCriticalPrefix => 'Xaalad EthioAlert oo aad u daran';

  @override
  String voiceWarningPrefix(String severity) {
    return 'Digniin EthioAlert $severity';
  }

  @override
  String forPlace(String place) {
    return ' $place';
  }

  @override
  String get national => 'Qaran';

  @override
  String get targetedArea => 'Aag la bartilmaameedsaday';

  @override
  String get stayAlert => 'Feejignaaw';
}
