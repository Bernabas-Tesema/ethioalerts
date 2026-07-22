// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EthioAlert';

  @override
  String get tagline => 'Emergency information, when it matters.';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navMap => 'Map';

  @override
  String get navHelp => 'Help';

  @override
  String get navProfile => 'Profile';

  @override
  String get sos => 'SOS';

  @override
  String get currentAlerts => 'Current alerts';

  @override
  String get alertsSubtitle => 'Official updates for your registered place';

  @override
  String get unableToLoadAlerts =>
      'Unable to load alerts. Please check your connection.';

  @override
  String get playVoiceWarning => 'Play voice warning';

  @override
  String get alertDetails => 'Alert details';

  @override
  String get viewEmergencyTips => 'View emergency tips';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get continueAction => 'Continue';

  @override
  String get createAccount => 'New to EthioAlert? Create an account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get registerTitle => 'Create account';

  @override
  String get verifyOtp => 'Verify code';

  @override
  String get otpHint => 'Enter the 6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get about => 'About EthioAlert';

  @override
  String get logOut => 'Log out';

  @override
  String get loading => 'Loading…';

  @override
  String get memberFallback => 'EthioAlert member';

  @override
  String get lowDataMode => 'Low data mode';

  @override
  String get lowDataModeSubtitle =>
      'Use text-first views and pause map imagery.';

  @override
  String get emergencyAlerts => 'Emergency alerts';

  @override
  String get emergencyAlertsSubtitle =>
      'Critical alerts are always prioritized.';

  @override
  String get languageSelected => 'Selected';

  @override
  String get languagePackNote =>
      'Choose your preferred language for the app and spoken alerts.';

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
  String get nearbyHelp => 'Nearby help';

  @override
  String get reportIncident => 'Report an incident';

  @override
  String get reportHelpText =>
      'Your report helps responders understand what is happening.';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get submitAnonymously => 'Submit anonymously';

  @override
  String get submitReport => 'Submit report';

  @override
  String get submitting => 'Submitting…';

  @override
  String get emergencySos => 'Emergency SOS';

  @override
  String get messageOptional => 'Message (optional)';

  @override
  String get sending => 'SENDING';

  @override
  String get iAmSafe => 'I am marked safe.';

  @override
  String get safeCheckIn => 'I am safe — check in';

  @override
  String get offlineGuide => 'Offline emergency guide';

  @override
  String get notifications => 'Notifications';

  @override
  String get aboutMessage =>
      'EthioAlert provides timely, accessible emergency information for communities across Ethiopia. Always follow guidance from authorized local responders.';

  @override
  String get emergencyTips => 'Emergency tips';

  @override
  String get onboardingTitle => 'Prepared. Connected. Safe.';

  @override
  String get onboardingMessage =>
      'Receive trusted alerts, find nearby help, and check in with loved ones during an emergency.';

  @override
  String get mapLowData => 'Low data mode is on. Map tiles are paused.';

  @override
  String get turnOff => 'Turn off';

  @override
  String get noAlertsPlace =>
      'No active emergency alerts for your registered place.';

  @override
  String get emergencyAlarm => 'Emergency alarm! Emergency alarm!';

  @override
  String get alarmRepeat => 'Alarm! Alarm!';

  @override
  String get voiceCriticalPrefix => 'Critical EthioAlert emergency';

  @override
  String voiceWarningPrefix(String severity) {
    return 'EthioAlert $severity warning';
  }

  @override
  String forPlace(String place) {
    return ' for $place';
  }

  @override
  String get national => 'National';

  @override
  String get targetedArea => 'Targeted area';

  @override
  String get stayAlert => 'Stay alert';
}
