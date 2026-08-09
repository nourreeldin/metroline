import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metroline/core/constants/app_colors.dart';
import 'package:metroline/core/constants/app_typography.dart';

/// Generates Light and Dark [ThemeData] for the Neo-Transit design system.
abstract class AppTheme {
  // ── Shared values ──
  static const _borderRadius = 8.0; // Default card radius
  static const _inputRadius = 8.0;

  // ───────────────────────── DARK THEME ─────────────────────────
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.surface,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.surface,
          primary: AppColors.primaryContainer,
          onPrimary: AppColors.onPrimaryContainer,
          secondary: AppColors.secondaryContainer,
          onSecondary: AppColors.onSecondaryContainer,
          tertiary: AppColors.tertiaryContainer,
          onTertiary: AppColors.onTertiaryContainer,
          error: AppColors.error,
          onError: AppColors.onError,
          onSurface: AppColors.onSurface,
          outline: AppColors.outline,
          outlineVariant: AppColors.outlineVariant,
        ),
        fontFamily: GoogleFonts.inter().fontFamily,
        textTheme: _buildTextTheme(AppColors.onSurface),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.onSurface,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.hankenGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryContainer,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surfaceContainerHigh,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
            side: const BorderSide(color: AppColors.outlineVariant, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide:
                const BorderSide(color: AppColors.primaryContainer, width: 1.5),
          ),
          hintStyle: AppTypography.bodyMd
              .copyWith(color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceContainer,
          selectedColor: AppColors.primaryContainer.withValues(alpha: 0.2),
          labelStyle: AppTypography.labelCaps,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.outlineVariant),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: AppColors.surfaceContainerLowest,
          selectedItemColor: AppColors.primaryContainer,
          unselectedItemColor: AppColors.onSurfaceVariant,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.outlineVariant,
          thickness: 0.5,
          space: 0,
        ),
      );

  // ───────────────────────── LIGHT THEME ─────────────────────────
  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightSurface,
        colorScheme: const ColorScheme.light(
          surface: AppColors.lightSurface,
          primary: AppColors.inversePrimary,
          onPrimary: AppColors.primary,
          secondary: AppColors.onSecondary,
          onSecondary: AppColors.secondaryContainer,
          error: AppColors.errorContainer,
          onError: AppColors.onErrorContainer,
          onSurface: AppColors.lightOnSurface,
          outline: AppColors.lightOutline,
          outlineVariant: AppColors.lightOutlineVariant,
        ),
        fontFamily: GoogleFonts.inter().fontFamily,
        textTheme: _buildTextTheme(AppColors.lightOnSurface),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.lightSurface,
          foregroundColor: AppColors.lightOnSurface,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.hankenGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.inversePrimary,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.lightSurfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
            side:
                const BorderSide(color: AppColors.lightOutlineVariant, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.lightSurfaceContainerHigh,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_inputRadius),
            borderSide:
                const BorderSide(color: AppColors.inversePrimary, width: 1.5),
          ),
          hintStyle: AppTypography.bodyMd.copyWith(
              color: AppColors.lightOnSurfaceVariant.withValues(alpha: 0.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.lightSurfaceContainerHigh,
          selectedColor: AppColors.inversePrimary.withValues(alpha: 0.15),
          labelStyle: AppTypography.labelCaps
              .copyWith(color: AppColors.lightOnSurface),
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.lightOutlineVariant),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: AppColors.lightSurfaceContainer,
          selectedItemColor: AppColors.inversePrimary,
          unselectedItemColor: AppColors.lightOnSurfaceVariant,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.lightOutlineVariant,
          thickness: 0.5,
          space: 0,
        ),
      );

  // ── Shared text theme builder ──
  static TextTheme _buildTextTheme(Color baseColor) => TextTheme(
        displayLarge: AppTypography.displayLg.copyWith(color: baseColor),
        headlineMedium: AppTypography.headlineMd.copyWith(color: baseColor),
        headlineSmall: AppTypography.headlineSm.copyWith(color: baseColor),
        bodyLarge: AppTypography.bodyLg.copyWith(color: baseColor),
        bodyMedium: AppTypography.bodyMd.copyWith(color: baseColor),
        bodySmall: AppTypography.bodySm.copyWith(color: baseColor),
        labelSmall: AppTypography.labelCaps.copyWith(color: baseColor),
      );
}
