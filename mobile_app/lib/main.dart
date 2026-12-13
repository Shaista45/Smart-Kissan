import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/theme.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'features/farm_notes/notes_provider.dart';
import 'features/reminders/reminders_provider.dart';
import 'features/scan_history/scan_history_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/weather/weather_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartKisaanApp());
}

class SmartKisaanApp extends StatelessWidget {
  const SmartKisaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LocaleProvider()..loadSavedLocale(),
        ),
        ChangeNotifierProvider(create: (_) => NotesProvider()..loadNotes()),
        ChangeNotifierProvider(
          create: (_) => RemindersProvider()..loadReminders(),
        ),
        ChangeNotifierProvider(
          create: (_) => ScanHistoryProvider()..loadScans(),
        ),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider()..fetchWeather(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final localeProvider = context.watch<LocaleProvider>();

          return MaterialApp(
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)?.appTitle ?? 'Smart Kisaan',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: localeProvider.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
