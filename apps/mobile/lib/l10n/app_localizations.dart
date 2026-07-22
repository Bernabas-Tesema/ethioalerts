import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_so.dart';
import 'app_localizations_ti.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('so'),
    Locale('ti')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'EthioAlert'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Emergency information, when it matters.'**
  String get tagline;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get navHelp;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @currentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Current alerts'**
  String get currentAlerts;

  /// No description provided for @alertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official updates for your registered place'**
  String get alertsSubtitle;

  /// No description provided for @unableToLoadAlerts.
  ///
  /// In en, this message translates to:
  /// **'Unable to load alerts. Please check your connection.'**
  String get unableToLoadAlerts;

  /// No description provided for @playVoiceWarning.
  ///
  /// In en, this message translates to:
  /// **'Play voice warning'**
  String get playVoiceWarning;

  /// No description provided for @alertDetails.
  ///
  /// In en, this message translates to:
  /// **'Alert details'**
  String get alertDetails;

  /// No description provided for @viewEmergencyTips.
  ///
  /// In en, this message translates to:
  /// **'View emergency tips'**
  String get viewEmergencyTips;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'New to EthioAlert? Create an account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyOtp;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpHint;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About EthioAlert'**
  String get about;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @memberFallback.
  ///
  /// In en, this message translates to:
  /// **'EthioAlert member'**
  String get memberFallback;

  /// No description provided for @lowDataMode.
  ///
  /// In en, this message translates to:
  /// **'Low data mode'**
  String get lowDataMode;

  /// No description provided for @lowDataModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use text-first views and pause map imagery.'**
  String get lowDataModeSubtitle;

  /// No description provided for @emergencyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Emergency alerts'**
  String get emergencyAlerts;

  /// No description provided for @emergencyAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Critical alerts are always prioritized.'**
  String get emergencyAlertsSubtitle;

  /// No description provided for @languageSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get languageSelected;

  /// No description provided for @languagePackNote.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app and spoken alerts.'**
  String get languagePackNote;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langAmharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ (Amharic)'**
  String get langAmharic;

  /// No description provided for @langOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromo'**
  String get langOromo;

  /// No description provided for @langTigrinya.
  ///
  /// In en, this message translates to:
  /// **'ትግርኛ (Tigrinya)'**
  String get langTigrinya;

  /// No description provided for @langSomali.
  ///
  /// In en, this message translates to:
  /// **'Soomaali (Somali)'**
  String get langSomali;

  /// No description provided for @nearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'Nearby help'**
  String get nearbyHelp;

  /// No description provided for @reportIncident.
  ///
  /// In en, this message translates to:
  /// **'Report an incident'**
  String get reportIncident;

  /// No description provided for @reportHelpText.
  ///
  /// In en, this message translates to:
  /// **'Your report helps responders understand what is happening.'**
  String get reportHelpText;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @submitAnonymously.
  ///
  /// In en, this message translates to:
  /// **'Submit anonymously'**
  String get submitAnonymously;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @emergencySos.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get emergencySos;

  /// No description provided for @messageOptional.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get messageOptional;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'SENDING'**
  String get sending;

  /// No description provided for @iAmSafe.
  ///
  /// In en, this message translates to:
  /// **'I am marked safe.'**
  String get iAmSafe;

  /// No description provided for @safeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'I am safe — check in'**
  String get safeCheckIn;

  /// No description provided for @offlineGuide.
  ///
  /// In en, this message translates to:
  /// **'Offline emergency guide'**
  String get offlineGuide;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @aboutMessage.
  ///
  /// In en, this message translates to:
  /// **'EthioAlert provides timely, accessible emergency information for communities across Ethiopia. Always follow guidance from authorized local responders.'**
  String get aboutMessage;

  /// No description provided for @emergencyTips.
  ///
  /// In en, this message translates to:
  /// **'Emergency tips'**
  String get emergencyTips;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepared. Connected. Safe.'**
  String get onboardingTitle;

  /// No description provided for @onboardingMessage.
  ///
  /// In en, this message translates to:
  /// **'Receive trusted alerts, find nearby help, and check in with loved ones during an emergency.'**
  String get onboardingMessage;

  /// No description provided for @mapLowData.
  ///
  /// In en, this message translates to:
  /// **'Low data mode is on. Map tiles are paused.'**
  String get mapLowData;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @noAlertsPlace.
  ///
  /// In en, this message translates to:
  /// **'No active emergency alerts for your registered place.'**
  String get noAlertsPlace;

  /// No description provided for @emergencyAlarm.
  ///
  /// In en, this message translates to:
  /// **'Emergency alarm! Emergency alarm!'**
  String get emergencyAlarm;

  /// No description provided for @alarmRepeat.
  ///
  /// In en, this message translates to:
  /// **'Alarm! Alarm!'**
  String get alarmRepeat;

  /// No description provided for @voiceCriticalPrefix.
  ///
  /// In en, this message translates to:
  /// **'Critical EthioAlert emergency'**
  String get voiceCriticalPrefix;

  /// No description provided for @voiceWarningPrefix.
  ///
  /// In en, this message translates to:
  /// **'EthioAlert {severity} warning'**
  String voiceWarningPrefix(String severity);

  /// No description provided for @forPlace.
  ///
  /// In en, this message translates to:
  /// **' for {place}'**
  String forPlace(String place);

  /// No description provided for @national.
  ///
  /// In en, this message translates to:
  /// **'National'**
  String get national;

  /// No description provided for @targetedArea.
  ///
  /// In en, this message translates to:
  /// **'Targeted area'**
  String get targetedArea;

  /// No description provided for @stayAlert.
  ///
  /// In en, this message translates to:
  /// **'Stay alert'**
  String get stayAlert;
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
      <String>['am', 'en', 'om', 'so', 'ti'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
    case 'so':
      return AppLocalizationsSo();
    case 'ti':
      return AppLocalizationsTi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
