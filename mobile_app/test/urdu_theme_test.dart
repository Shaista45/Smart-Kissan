import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Offline Noto Nastaliq Urdu font assets exist in bundle', () async {
    GoogleFonts.config.allowRuntimeFetching = false;

    final regularBytes = await rootBundle.load(
      'assets/fonts/NotoNastaliqUrdu-Regular.ttf',
    );
    final boldBytes = await rootBundle.load(
      'assets/fonts/NotoNastaliqUrdu-Bold.ttf',
    );

    expect(regularBytes.lengthInBytes, greaterThan(0));
    expect(boldBytes.lengthInBytes, greaterThan(0));
  });

  test('AppTheme builds Nastaliq theme for Urdu and keeps English clean', () {
    GoogleFonts.config.allowRuntimeFetching = false;

    final enTheme = AppTheme.buildTheme(const Locale('en'));
    final urTheme = AppTheme.buildTheme(const Locale('ur'));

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
            return Scaffold(
              body: Center(child: Text(l10n.cropDiagnosis)),
            );
          },
        ),
      ),
    );
    await tester.pump();

    expect(detectedDirection, TextDirection.rtl);
    expect(find.text('فصل کی تشخیص'), findsOneWidget);
  });
}
