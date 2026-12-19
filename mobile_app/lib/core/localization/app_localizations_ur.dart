// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'سمارٹ کسان';

  @override
  String get navHome => 'ہوم';

  @override
  String get navLibrary => 'لائبریری';

  @override
  String get navNotes => 'نوٹس';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get hiFarmer => 'السلام علیکم، کسان 👋';

  @override
  String welcomeUser(String name) {
    return 'خوش آمدید، $name 👋';
  }

  @override
  String hiUser(String name) {
    return 'السلام علیکم، $name 👋';
  }

  @override
  String get weatherForecast => 'موسم کی پیشن گوئی';

  @override
  String get viewForecast => 'تفصیل دیکھیں';

  @override
  String humidityLabel(int percent) {
    return 'نمی: $percent%';
  }

  @override
  String windLabel(int speed) {
    return 'ہوا: $speed کلومیٹر/گھنٹہ';
  }

  @override
  String confidencePercent(int percent) {
    return '$percent% اعتماد';
  }

  @override
  String get loadingLabel => 'لوڈ ہو رہا ہے...';

  @override
  String get cropDiagnosis => 'فصل کی تشخیص';

  @override
  String get cropDiagnosisSubtitle =>
      'اے آئی اسکیننگ کے ذریعے فصلوں کی بیماریوں کی فوری تشخیص کریں۔';

  @override
  String get scanYourCrop => 'اپنی فصل اسکین کریں';

  @override
  String get totalScans => 'کل اسکین';

  @override
  String get healthy => 'صحت مند';

  @override
  String get diseases => 'بیماریاں';

  @override
  String get recentActivity => 'حالیہ سرگرمی';

  @override
  String get viewHistory => 'تاریخ دیکھیں';

  @override
  String get diseaseNorthernLeafBlight => 'ناردرن لیف بلائٹ';

  @override
  String get diseaseCommonRust => 'عام زنگ (کامن رسٹ)';

  @override
  String get diseaseAnthracnoseRedRot => 'اینتھراکنوز / ریڈ راٹ';

  @override
  String get diseaseSorghumRust => 'جوار کا زنگ';

  @override
  String get cropEncyclopedia => 'فصلوں کی انسائیکلوپیڈیا';

  @override
  String get searchDiseasesHint => 'بیماریاں یا علامات تلاش کریں...';

  @override
  String get allCrops => 'تمام فصلیں';

  @override
  String get maize => 'مکئی';

  @override
  String get sorghum => 'جوار';

  @override
  String get noMatchingDiseases => 'کوئی بیماری نہیں ملی۔';

  @override
  String get filterEncyclopedia => 'انسائیکلوپیڈیا فلٹر';

  @override
  String get cropLabel => 'فصل';

  @override
  String get severityLabel => 'شدت';

  @override
  String get applyFilters => 'فلٹر لاگو کریں';

  @override
  String get farmLogs => 'فارم لاگز';

  @override
  String get searchNotesHint => 'نوٹس تلاش کریں...';

  @override
  String get noMatchingNotes => 'کوئی فارم نوٹ نہیں ملا۔';

  @override
  String get scanHistoryTitle => 'اسکین کی تاریخ';

  @override
  String get allScans => 'تمام اسکین';

  @override
  String get settingsAndProfile => 'ترتیبات اور پروفائل';

  @override
  String get accountSettings => 'اکاؤنٹ کی ترتیبات';

  @override
  String get appSettings => 'ایپ کی ترتیبات';

  @override
  String get personalInformation => 'ذاتی معلومات';

  @override
  String get remindersAndAlerts => 'یاد دہانیاں اور الرٹس';

  @override
  String get scanHistory => 'اسکین کی تاریخ';

  @override
  String get language => 'زبان';

  @override
  String get darkMode => 'ڈارک موڈ';

  @override
  String get signOut => 'لاگ آؤٹ';

  @override
  String get signOutConfirm => 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟';

  @override
  String get cancelLabel => 'منسوخ کریں';

  @override
  String get languageTitle => 'زبان';

  @override
  String get searchLanguageHint => 'زبان تلاش کریں...';

  @override
  String get applyLanguage => 'زبان لاگو کریں';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get accountSection => 'اکاؤنٹ';

  @override
  String get preferencesSection => 'ترجیحات';

  @override
  String get supportLegalSection => 'مدد اور قانونی';

  @override
  String get emailNotifications => 'ای میل اطلاعات';

  @override
  String get pushNotifications => 'پش اطلاعات';

  @override
  String get locationServices => 'لوکیشن سروسز';

  @override
  String get helpCenter => 'ہیلپ سینٹر';

  @override
  String get privacyPolicy => 'پرائیویسی پالیسی';

  @override
  String get termsOfService => 'استعمال کی شرائط';

  @override
  String get remindersTitle => 'یاد دہانیاں';

  @override
  String get today => 'آج';

  @override
  String get tomorrow => 'کل';

  @override
  String get noRemindersToday => 'آج کے لیے کوئی یاد دہانی نہیں ہے۔';

  @override
  String get noRemindersTomorrow => 'کل کے لیے کوئی یاد دہانی نہیں ہے۔';

  @override
  String get editProfile => 'پروفائل میں ترمیم';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get diseaseDetailTitle => 'بیماری کی تفصیل';

  @override
  String get infectedLeafBanner => 'متاثرہ پتے کی علامات کی تصویر';

  @override
  String get overview => 'جائزہ';

  @override
  String get identificationAndSymptoms => 'شناخت اور علامات';

  @override
  String get recommendedManagement => 'تجویز کردہ تدارک';

  @override
  String get chemicalTreatment => 'کیمیائی علاج';

  @override
  String get organicTreatment => 'نامیاتی علاج';

  @override
  String get preventionAndHygiene => 'بچاؤ اور کھیت کی صفائی';

  @override
  String get dosageLabel => 'خوراک';

  @override
  String get scheduleLabel => 'شیڈول';

  @override
  String get precautionLabel => 'احتیاط';

  @override
  String get high => 'زیادہ';

  @override
  String get medium => 'درمیانہ';

  @override
  String get moderate => 'درمیانہ';

  @override
  String get low => 'کم';

  @override
  String get maizeUpper => 'مکئی';

  @override
  String get sorghumUpper => 'جوار';

  @override
  String get fungal => 'پھپھوندی';

  @override
  String affectsCropLabel(String crop) {
    return '$crop کی فصلوں کو متاثر کرتی ہے';
  }

  @override
  String get skip => 'چھوڑیں';

  @override
  String get next => 'اگلا';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get onboardingTitle1 => 'مکئی اور جوار کی بیماریوں کی تشخیص';

  @override
  String get onboardingDesc1 =>
      'فصل کے پتے پر کیمرہ رکھیں اور اے آئی کی مدد سے بیماری کی فوری اور درست تشخیص کریں۔';

  @override
  String get onboardingTitle2 => 'فوری علاج اور بیماریوں کی لائبریری';

  @override
  String get onboardingDesc2 =>
      'کیمیائی اور نامیاتی علاج، بچاؤ کی تدابیر اور دو لسانی زرعی معلومات فوری حاصل کریں۔';

  @override
  String get onboardingTitle3 => 'قریبی زرعی اسٹورز اور اسمارٹ یاد دہانیاں';

  @override
  String get onboardingDesc3 =>
      'اپنے قریبی مستند زرعی اسٹورز تلاش کریں اور بروقت اسپرے و آبپاشی کی یاد دہانیاں حاصل کریں۔';

  @override
  String get rememberMe => 'مجھے یاد رکھیں';
}
