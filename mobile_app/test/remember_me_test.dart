import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_app/core/localization/app_localizations.dart';
import 'package:mobile_app/core/localization/locale_provider.dart';
import 'package:mobile_app/core/services/api_service.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/authentication/auth_provider.dart';
import 'package:mobile_app/features/authentication/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ApiService respects persist flag and signOut preserves remembered email', () async {
    SharedPreferences.setMockInitialValues({
      'remember_me': true,
      'remembered_email': 'farmer@smartkisaan.pk',
    });

    final api = ApiService();
    await api.saveSession(
      token: 'session-only-jwt',
      user: {'id': 'u1', 'full_name': 'Farmer', 'email': 'farmer@smartkisaan.pk'},
      persist: false,
    );

    expect(await api.getToken(), 'session-only-jwt');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_jwt_token_v1'), isNull);

    await api.saveSession(
      token: 'persisted-jwt',
      user: {'id': 'u1', 'full_name': 'Farmer', 'email': 'farmer@smartkisaan.pk'},
      persist: true,
    );
    expect(prefs.getString('auth_jwt_token_v1'), 'persisted-jwt');

    await api.clearSession();
    expect(await api.getToken(), isNull);
    expect(prefs.getString('auth_jwt_token_v1'), isNull);
    expect(prefs.getBool('remember_me'), isTrue);
    expect(prefs.getString('remembered_email'), 'farmer@smartkisaan.pk');
  });

  testWidgets('LoginScreen loads remembered email and renders localized Remember Me', (
    WidgetTester tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'remember_me': true,
      'remembered_email': 'ali@farm.pk',
    });

    final localeProvider = LocaleProvider();
    final authProvider = AuthProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: localeProvider),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.buildTheme(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Remember Me'), findsOneWidget);
    expect(find.text('ali@farm.pk'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

    await tester.tap(find.text('Remember Me'));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

    await localeProvider.setLocale('ur');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: localeProvider),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: MaterialApp(
          locale: const Locale('ur'),
          theme: AppTheme.buildTheme(const Locale('ur')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مجھے یاد رکھیں'), findsOneWidget);
  });
}
