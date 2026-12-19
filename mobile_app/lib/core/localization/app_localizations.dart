import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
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
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Kisaan'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @hiFarmer.
  ///
  /// In en, this message translates to:
  /// **'Hi, Farmer 👋'**
  String get hiFarmer;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name} 👋'**
  String welcomeUser(String name);

  /// No description provided for @hiUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name} 👋'**
  String hiUser(String name);

  /// No description provided for @weatherForecast.
  ///
  /// In en, this message translates to:
  /// **'WEATHER FORECAST'**
  String get weatherForecast;

  /// No description provided for @viewForecast.
  ///
  /// In en, this message translates to:
  /// **'View Forecast'**
  String get viewForecast;

  /// No description provided for @humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity: {percent}%'**
  String humidityLabel(int percent);

  /// No description provided for @windLabel.
  ///
  /// In en, this message translates to:
  /// **'Wind: {speed} km/h'**
  String windLabel(int speed);

  /// No description provided for @confidencePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Confidence'**
  String confidencePercent(int percent);

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'LOADING...'**
  String get loadingLabel;

  /// No description provided for @cropDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Crop Diagnosis'**
  String get cropDiagnosis;

  /// No description provided for @cropDiagnosisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Detect crop diseases instantly with AI-powered scanning.'**
  String get cropDiagnosisSubtitle;

  /// No description provided for @scanYourCrop.
  ///
  /// In en, this message translates to:
  /// **'Scan Your Crop'**
  String get scanYourCrop;

  /// No description provided for @totalScans.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SCANS'**
  String get totalScans;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'HEALTHY'**
  String get healthy;

  /// No description provided for @diseases.
  ///
  /// In en, this message translates to:
  /// **'DISEASES'**
  String get diseases;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'RECENT ACTIVITY'**
  String get recentActivity;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View History'**
  String get viewHistory;

  /// No description provided for @diseaseNorthernLeafBlight.
  ///
  /// In en, this message translates to:
  /// **'Northern Leaf Blight'**
  String get diseaseNorthernLeafBlight;

  /// No description provided for @diseaseCommonRust.
  ///
  /// In en, this message translates to:
  /// **'Common Rust'**
  String get diseaseCommonRust;

  /// No description provided for @diseaseAnthracnoseRedRot.
  ///
  /// In en, this message translates to:
  /// **'Anthracnose / Red Rot'**
  String get diseaseAnthracnoseRedRot;

  /// No description provided for @diseaseSorghumRust.
  ///
  /// In en, this message translates to:
  /// **'Sorghum Rust'**
  String get diseaseSorghumRust;

  /// No description provided for @cropEncyclopedia.
  ///
  /// In en, this message translates to:
  /// **'Crop Encyclopedia'**
  String get cropEncyclopedia;

  /// No description provided for @searchDiseasesHint.
  ///
  /// In en, this message translates to:
  /// **'Search diseases or symptoms...'**
  String get searchDiseasesHint;

  /// No description provided for @allCrops.
  ///
  /// In en, this message translates to:
  /// **'All Crops'**
  String get allCrops;

  /// No description provided for @maize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get maize;

  /// No description provided for @sorghum.
  ///
  /// In en, this message translates to:
  /// **'Sorghum'**
  String get sorghum;

  /// No description provided for @noMatchingDiseases.
  ///
  /// In en, this message translates to:
  /// **'No matching diseases found.'**
  String get noMatchingDiseases;

  /// No description provided for @filterEncyclopedia.
  ///
  /// In en, this message translates to:
  /// **'FILTER ENCYCLOPEDIA'**
  String get filterEncyclopedia;

  /// No description provided for @cropLabel.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropLabel;

  /// No description provided for @severityLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severityLabel;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @farmLogs.
  ///
  /// In en, this message translates to:
  /// **'Farm Logs'**
  String get farmLogs;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes...'**
  String get searchNotesHint;

  /// No description provided for @noMatchingNotes.
  ///
  /// In en, this message translates to:
  /// **'No matching farm notes.'**
  String get noMatchingNotes;

  /// No description provided for @scanHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get scanHistoryTitle;

  /// No description provided for @allScans.
  ///
  /// In en, this message translates to:
  /// **'All Scans'**
  String get allScans;

  /// No description provided for @settingsAndProfile.
  ///
  /// In en, this message translates to:
  /// **'Settings & Profile'**
  String get settingsAndProfile;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT SETTINGS'**
  String get accountSettings;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'APP SETTINGS'**
  String get appSettings;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @remindersAndAlerts.
  ///
  /// In en, this message translates to:
  /// **'Reminders & Alerts'**
  String get remindersAndAlerts;

  /// No description provided for @scanHistory.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get scanHistory;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @searchLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Search language...'**
  String get searchLanguageHint;

  /// No description provided for @applyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Apply Language'**
  String get applyLanguage;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get accountSection;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferencesSection;

  /// No description provided for @supportLegalSection.
  ///
  /// In en, this message translates to:
  /// **'SUPPORT & LEGAL'**
  String get supportLegalSection;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get emailNotifications;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @locationServices.
  ///
  /// In en, this message translates to:
  /// **'Location Services'**
  String get locationServices;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'TOMORROW'**
  String get tomorrow;

  /// No description provided for @noRemindersToday.
  ///
  /// In en, this message translates to:
  /// **'No reminders for today.'**
  String get noRemindersToday;

  /// No description provided for @noRemindersTomorrow.
  ///
  /// In en, this message translates to:
  /// **'No reminders for tomorrow.'**
  String get noRemindersTomorrow;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @diseaseDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'DISEASE DETAIL'**
  String get diseaseDetailTitle;

  /// No description provided for @infectedLeafBanner.
  ///
  /// In en, this message translates to:
  /// **'INFECTED LEAF SYMPTOM IMAGE'**
  String get infectedLeafBanner;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get overview;

  /// No description provided for @identificationAndSymptoms.
  ///
  /// In en, this message translates to:
  /// **'IDENTIFICATION & SYMPTOMS'**
  String get identificationAndSymptoms;

  /// No description provided for @recommendedManagement.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED MANAGEMENT'**
  String get recommendedManagement;

  /// No description provided for @chemicalTreatment.
  ///
  /// In en, this message translates to:
  /// **'CHEMICAL TREATMENT'**
  String get chemicalTreatment;

  /// No description provided for @organicTreatment.
  ///
  /// In en, this message translates to:
  /// **'ORGANIC TREATMENT'**
  String get organicTreatment;

  /// No description provided for @preventionAndHygiene.
  ///
  /// In en, this message translates to:
  /// **'PREVENTION & FIELD HYGIENE'**
  String get preventionAndHygiene;

  /// No description provided for @dosageLabel.
  ///
  /// In en, this message translates to:
  /// **'DOSAGE'**
  String get dosageLabel;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULE'**
  String get scheduleLabel;

  /// No description provided for @precautionLabel.
  ///
  /// In en, this message translates to:
  /// **'PRECAUTION'**
  String get precautionLabel;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'HIGH'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get medium;

  /// No description provided for @moderate.
  ///
  /// In en, this message translates to:
  /// **'MODERATE'**
  String get moderate;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get low;

  /// No description provided for @maizeUpper.
  ///
  /// In en, this message translates to:
  /// **'MAIZE'**
  String get maizeUpper;

  /// No description provided for @sorghumUpper.
  ///
  /// In en, this message translates to:
  /// **'SORGHUM'**
  String get sorghumUpper;

  /// No description provided for @fungal.
  ///
  /// In en, this message translates to:
  /// **'FUNGAL'**
  String get fungal;

  /// No description provided for @affectsCropLabel.
  ///
  /// In en, this message translates to:
  /// **'Affects {crop} crops'**
  String affectsCropLabel(String crop);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Detect Maize & Sorghum\nDiseases'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a crop leaf to identify diseases instantly with AI precision.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Instant Treatment &\nDisease Library'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Access chemical and organic remedies, prevention guides, and bilingual disease insights.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Nearby Agri-Stores &\nSmart Reminders'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Find trusted pesticide shops around you and stay ahead with timely spray reminders.'**
  String get onboardingDesc3;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
