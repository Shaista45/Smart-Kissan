import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/localization/locale_provider.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/onboarding/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Offline font assets exist in bundle for EN and UR', () async {
    GoogleFonts.config.allowRuntimeFetching = false;

    for (final path in [
      'assets/fonts/NotoNastaliqUrdu-Regular.ttf',
      'assets/fonts/NotoNastaliqUrdu-Bold.ttf',
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
    ]) {
      final bytes = await rootBundle.load(path);
      expect(bytes.lengthInBytes, greaterThan(0), reason: 'Missing $path');
    }
  });

  test('AppTheme builds PlusJakartaSans for EN and Nastaliq for UR', () {
    GoogleFonts.config.allowRuntimeFetching = false;

    final enTheme = AppTheme.buildTheme(const Locale('en'));
    final urTheme = AppTheme.buildTheme(const Locale('ur'));

    expect(
      enTheme.textTheme.bodyMedium?.fontFamily,
      contains('PlusJakartaSans'),
    );
    expect(
      enTheme.textTheme.headlineSmall?.fontFamily,
      contains('PlusJakartaSans'),
    );
    expect(
      enTheme.textTheme.bodyMedium?.fontFamily?.contains('NotoNastaliqUrdu') ??
          false,
      isFalse,
    );

    expect(
      urTheme.textTheme.bodyMedium?.fontFamily,
      contains('NotoNastaliqUrdu'),
    );
    expect(urTheme.textTheme.bodyMedium?.fontWeight, FontWeight.w400);
    expect(urTheme.textTheme.bodyMedium?.height, greaterThanOrEqualTo(1.9));

    expect(
      urTheme.textTheme.titleLarge?.fontFamily,
      contains('NotoNastaliqUrdu'),
    );
    expect(urTheme.textTheme.titleLarge?.fontWeight, FontWeight.w700);
    expect(urTheme.textTheme.titleLarge?.height, greaterThanOrEqualTo(1.9));
  });

  testWidgets('Urdu locale applies RTL directionality and Urdu strings', (
    WidgetTester tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    late TextDirection detectedDirection;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ur'),
        theme: AppTheme.buildTheme(const Locale('ur')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            detectedDirection = Directionality.of(context);
            final l10n = AppLocalizations.of(context)!;
            return Scaffold(body: Center(child: Text(l10n.cropDiagnosis)));
          },
        ),
      ),
    );
    await tester.pump();

    expect(detectedDirection, TextDirection.rtl);
    expect(find.text('فصل کی تشخیص'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders all slides in English and Urdu offline', (
    WidgetTester tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    SharedPreferences.setMockInitialValues({});
    final localeProvider = LocaleProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: localeProvider,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.buildTheme(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Detect Maize & Sorghum\nDiseases'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Instant Treatment &\nDisease Library'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Nearby Agri-Stores &\nSmart Reminders'), findsOneWidget);

    await localeProvider.setLocale('ur');
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: localeProvider,
        child: MaterialApp(
          locale: const Locale('ur'),
          theme: AppTheme.buildTheme(const Locale('ur')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('چھوڑیں'), findsOneWidget);
    expect(find.text('شروع کریں'), findsOneWidget);
    expect(find.text('قریبی زرعی اسٹورز اور اسمارٹ یاد دہانیاں'), findsOneWidget);
  });
}
