import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';

class AppTheme {
  static ThemeData get lightTheme => buildTheme(const Locale('en'));

  static ThemeData buildTheme(Locale locale) {
    final bool isUrdu = locale.languageCode == 'ur';

    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primaryOlive,
        onPrimary: Colors.white,
        secondary: AppColors.warmOrange,
        onSecondary: Colors.white,
        tertiary: AppColors.slateSky,
        onTertiary: Colors.white,
        error: Color(0xFFBA1A1A),
        onError: Colors.white,
        surface: Colors.white,
        onSurface: AppColors.textDark,
        surfaceContainerHighest: AppColors.creamWheat,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.primaryOlive,
        foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.creamWheat,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryOlive);
          }
          return const IconThemeData(color: AppColors.textMuted);
        }),
      ),
    );

    if (!isUrdu) {
      final jakartaTextTheme = _buildPlusJakartaTextTheme(baseTheme.textTheme);
      final jakartaPrimaryTextTheme = _buildPlusJakartaTextTheme(
        baseTheme.primaryTextTheme,
      );

      return baseTheme.copyWith(
        textTheme: jakartaTextTheme,
        primaryTextTheme: jakartaPrimaryTextTheme,
        appBarTheme: baseTheme.appBarTheme.copyWith(
          titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryOlive,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            elevation: 2,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        chipTheme: baseTheme.chipTheme.copyWith(
          labelStyle: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      );
    }

    final nastaliqTextTheme = _buildNastaliqTextTheme(baseTheme.textTheme);

    return baseTheme.copyWith(
      textTheme: nastaliqTextTheme,
      primaryTextTheme: _buildNastaliqTextTheme(baseTheme.primaryTextTheme),
      appBarTheme: baseTheme.appBarTheme.copyWith(
        titleTextStyle: GoogleFonts.notoNastaliqUrdu(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.95,
          color: Colors.white,
        ).copyWith(leadingDistribution: TextLeadingDistribution.even),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOlive,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: GoogleFonts.notoNastaliqUrdu(
            height: 1.95,
            fontWeight: FontWeight.w700,
          ).copyWith(leadingDistribution: TextLeadingDistribution.even),
          elevation: 2,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.notoNastaliqUrdu(
            height: 1.95,
            fontWeight: FontWeight.w700,
          ).copyWith(leadingDistribution: TextLeadingDistribution.even),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: GoogleFonts.notoNastaliqUrdu(
            height: 1.95,
            fontWeight: FontWeight.w700,
          ).copyWith(leadingDistribution: TextLeadingDistribution.even),
        ),
      ),
      chipTheme: baseTheme.chipTheme.copyWith(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: GoogleFonts.notoNastaliqUrdu(
          height: 1.95,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textDark,
        ).copyWith(leadingDistribution: TextLeadingDistribution.even),
      ),
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  /// Applies [GoogleFonts.plusJakartaSansTextTheme] across all typography roles
  /// while normalizing weights to the four bundled offline assets (w400-w700).
  static TextTheme _buildPlusJakartaTextTheme(TextTheme base) {
    TextStyle normalize(TextStyle? source, {FontWeight fallback = FontWeight.w400}) {
      final int value = source?.fontWeight?.value ?? fallback.value;
      final FontWeight resolved;
      if (value >= 700) {
        resolved = FontWeight.w700;
      } else if (value >= 600) {
        resolved = FontWeight.w600;
      } else if (value >= 500) {
        resolved = FontWeight.w500;
      } else {
        resolved = FontWeight.w400;
      }
      return (source ?? const TextStyle()).copyWith(
        fontWeight: resolved,
        fontStyle: FontStyle.normal,
      );
    }

    final normalizedBase = TextTheme(
      displayLarge: normalize(base.displayLarge, fallback: FontWeight.w700),
      displayMedium: normalize(base.displayMedium, fallback: FontWeight.w700),
      displaySmall: normalize(base.displaySmall, fallback: FontWeight.w700),
      headlineLarge: normalize(base.headlineLarge, fallback: FontWeight.w700),
      headlineMedium: normalize(base.headlineMedium, fallback: FontWeight.w700),
      headlineSmall: normalize(base.headlineSmall, fallback: FontWeight.w700),
      titleLarge: normalize(base.titleLarge, fallback: FontWeight.w700),
      titleMedium: normalize(base.titleMedium, fallback: FontWeight.w600),
      titleSmall: normalize(base.titleSmall, fallback: FontWeight.w600),
      bodyLarge: normalize(base.bodyLarge),
      bodyMedium: normalize(base.bodyMedium),
      bodySmall: normalize(base.bodySmall),
      labelLarge: normalize(base.labelLarge, fallback: FontWeight.w600),
      labelMedium: normalize(base.labelMedium, fallback: FontWeight.w500),
      labelSmall: normalize(base.labelSmall, fallback: FontWeight.w500),
    );

    return GoogleFonts.plusJakartaSansTextTheme(normalizedBase);
  }

  /// Normalizes all weights strictly to [FontWeight.w400] (Regular) and
  /// [FontWeight.w700] (Bold) so [GoogleFonts.notoNastaliqUrdu] always resolves
  /// directly to the bundled Regular and Bold .ttf assets offline.
  static TextTheme _buildNastaliqTextTheme(TextTheme base) {
    const double nastaliqHeight = 1.95;

    TextStyle styleFor(TextStyle? source, {bool defaultBold = false}) {
      final int weightValue =
          source?.fontWeight?.value ?? (defaultBold ? 700 : 400);
      final FontWeight resolvedWeight = weightValue >= 600
          ? FontWeight.w700
          : FontWeight.w400;
      return GoogleFonts.notoNastaliqUrdu(
        textStyle: source?.copyWith(fontWeight: resolvedWeight),
        fontWeight: resolvedWeight,
        height: nastaliqHeight,
      ).copyWith(leadingDistribution: TextLeadingDistribution.even);
    }

    return TextTheme(
      displayLarge: styleFor(base.displayLarge, defaultBold: true),
      displayMedium: styleFor(base.displayMedium, defaultBold: true),
      displaySmall: styleFor(base.displaySmall, defaultBold: true),
      headlineLarge: styleFor(base.headlineLarge, defaultBold: true),
      headlineMedium: styleFor(base.headlineMedium, defaultBold: true),
      headlineSmall: styleFor(base.headlineSmall, defaultBold: true),
      titleLarge: styleFor(base.titleLarge, defaultBold: true),
      titleMedium: styleFor(base.titleMedium, defaultBold: true),
      titleSmall: styleFor(base.titleSmall, defaultBold: true),
      bodyLarge: styleFor(base.bodyLarge),
      bodyMedium: styleFor(base.bodyMedium),
      bodySmall: styleFor(base.bodySmall),
      labelLarge: styleFor(base.labelLarge, defaultBold: true),
      labelMedium: styleFor(base.labelMedium),
      labelSmall: styleFor(base.labelSmall),
    );
  }
}
