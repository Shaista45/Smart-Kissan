// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Kisaan';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navNotes => 'Notes';

  @override
  String get navProfile => 'Profile';

  @override
  String get hiFarmer => 'Hi, Farmer 👋';

  @override
  String welcomeUser(String name) {
    return 'Hi, $name 👋';
  }

  @override
  String hiUser(String name) {
    return 'Hi, $name 👋';
  }

  @override
  String get weatherForecast => 'WEATHER FORECAST';

  @override
  String get viewForecast => 'View Forecast';

  @override
  String humidityLabel(int percent) {
    return 'Humidity: $percent%';
  }

  @override
  String windLabel(int speed) {
    return 'Wind: $speed km/h';
  }

  @override
  String confidencePercent(int percent) {
    return '$percent% Confidence';
  }

  @override
  String get loadingLabel => 'LOADING...';

  @override
  String get cropDiagnosis => 'Crop Diagnosis';

  @override
  String get cropDiagnosisSubtitle =>
      'Detect crop diseases instantly with AI-powered scanning.';

  @override
  String get scanYourCrop => 'Scan Your Crop';

  @override
  String get totalScans => 'TOTAL SCANS';

  @override
  String get healthy => 'HEALTHY';

  @override
  String get diseases => 'DISEASES';

  @override
  String get recentActivity => 'RECENT ACTIVITY';

  @override
  String get viewHistory => 'View History';

  @override
  String get diseaseNorthernLeafBlight => 'Northern Leaf Blight';

  @override
  String get diseaseCommonRust => 'Common Rust';

  @override
  String get diseaseAnthracnoseRedRot => 'Anthracnose / Red Rot';

  @override
  String get diseaseSorghumRust => 'Sorghum Rust';

  @override
  String get cropEncyclopedia => 'Crop Encyclopedia';

  @override
  String get searchDiseasesHint => 'Search diseases or symptoms...';

  @override
  String get allCrops => 'All Crops';

  @override
  String get maize => 'Maize';

  @override
  String get sorghum => 'Sorghum';

  @override
  String get noMatchingDiseases => 'No matching diseases found.';

  @override
  String get filterEncyclopedia => 'FILTER ENCYCLOPEDIA';

  @override
  String get cropLabel => 'Crop';

  @override
  String get severityLabel => 'Severity';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get farmLogs => 'Farm Logs';

  @override
  String get searchNotesHint => 'Search notes...';

  @override
  String get noMatchingNotes => 'No matching farm notes.';

  @override
  String get scanHistoryTitle => 'Scan History';

  @override
  String get allScans => 'All Scans';

  @override
  String get settingsAndProfile => 'Settings & Profile';

  @override
  String get accountSettings => 'ACCOUNT SETTINGS';

  @override
  String get appSettings => 'APP SETTINGS';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get remindersAndAlerts => 'Reminders & Alerts';

  @override
  String get scanHistory => 'Scan History';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get languageTitle => 'Language';

  @override
  String get searchLanguageHint => 'Search language...';

  @override
  String get applyLanguage => 'Apply Language';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountSection => 'ACCOUNT';

  @override
  String get preferencesSection => 'PREFERENCES';

  @override
  String get supportLegalSection => 'SUPPORT & LEGAL';

  @override
  String get emailNotifications => 'Email Notifications';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get locationServices => 'Location Services';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get today => 'TODAY';

  @override
  String get tomorrow => 'TOMORROW';

  @override
  String get noRemindersToday => 'No reminders for today.';

  @override
  String get noRemindersTomorrow => 'No reminders for tomorrow.';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get diseaseDetailTitle => 'DISEASE DETAIL';

  @override
  String get infectedLeafBanner => 'INFECTED LEAF SYMPTOM IMAGE';

  @override
  String get overview => 'OVERVIEW';

  @override
  String get identificationAndSymptoms => 'IDENTIFICATION & SYMPTOMS';

  @override
  String get recommendedManagement => 'RECOMMENDED MANAGEMENT';

  @override
  String get chemicalTreatment => 'CHEMICAL TREATMENT';

  @override
  String get organicTreatment => 'ORGANIC TREATMENT';

  @override
  String get preventionAndHygiene => 'PREVENTION & FIELD HYGIENE';

  @override
  String get dosageLabel => 'DOSAGE';

  @override
  String get scheduleLabel => 'SCHEDULE';

  @override
  String get precautionLabel => 'PRECAUTION';

  @override
  String get high => 'HIGH';

  @override
  String get medium => 'MEDIUM';

  @override
  String get moderate => 'MODERATE';

  @override
  String get low => 'LOW';

  @override
  String get maizeUpper => 'MAIZE';

  @override
  String get sorghumUpper => 'SORGHUM';

  @override
  String get fungal => 'FUNGAL';

  @override
  String affectsCropLabel(String crop) {
    return 'Affects $crop crops';
  }

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String get onboardingTitle1 => 'Detect Maize & Sorghum\nDiseases';

  @override
  String get onboardingDesc1 =>
      'Point your camera at a crop leaf to identify diseases instantly with AI precision.';

  @override
  String get onboardingTitle2 => 'Instant Treatment &\nDisease Library';

  @override
  String get onboardingDesc2 =>
      'Access chemical and organic remedies, prevention guides, and bilingual disease insights.';

  @override
  String get onboardingTitle3 => 'Nearby Agri-Stores &\nSmart Reminders';

  @override
  String get onboardingDesc3 =>
      'Find trusted pesticide shops around you and stay ahead with timely spray reminders.';

  @override
  String get rememberMe => 'Remember Me';
}
