import 'package:flutter/material.dart';

/// Neo-Transit Design System color palette.
/// Source of truth: DESIGN.md color tokens.
abstract class AppColors {
  // ── Surface & Backgrounds (Dark Mode) ──
  static const surface = Color(0xFF0D1516);
  static const surfaceDim = Color(0xFF0D1516);
  static const surfaceBright = Color(0xFF333A3C);
  static const surfaceContainerLowest = Color(0xFF080F11);
  static const surfaceContainerLow = Color(0xFF151D1E);
  static const surfaceContainer = Color(0xFF192122);
  static const surfaceContainerHigh = Color(0xFF242B2D);
  static const surfaceContainerHighest = Color(0xFF2E3638);
  static const onSurface = Color(0xFFDCE4E5);
  static const onSurfaceVariant = Color(0xFFBAC9CC);
  static const inverseSurface = Color(0xFFDCE4E5);
  static const inverseOnSurface = Color(0xFF2A3233);
  static const outline = Color(0xFF849396);
  static const outlineVariant = Color(0xFF3B494C);
  static const surfaceTint = Color(0xFF00DAF3);

  // ── Primary ──
  static const primary = Color(0xFFC3F5FF);
  static const onPrimary = Color(0xFF00363D);
  static const primaryContainer = Color(0xFF00E5FF);
  static const onPrimaryContainer = Color(0xFF00626E);
  static const inversePrimary = Color(0xFF006875);

  // ── Secondary ──
  static const secondary = Color(0xFFFFFFFF);
  static const onSecondary = Color(0xFF253600);
  static const secondaryContainer = Color(0xFFB7F700);
  static const onSecondaryContainer = Color(0xFF506E00);

  // ── Tertiary ──
  static const tertiary = Color(0xFFFFEAC0);
  static const onTertiary = Color(0xFF3E2E00);
  static const tertiaryContainer = Color(0xFFFEC931);
  static const onTertiaryContainer = Color(0xFF6F5500);

  // ── Error ──
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);
  static const onErrorContainer = Color(0xFFFFDAD6);

  // ── Transit Mode Taxonomy ──
  static const transitMetro = Color(0xFF00E5FF);    // Electric Blue
  static const transitLrt = Color(0xFFBDFF00);       // Acid Green
  static const transitMonorail = Color(0xFFCC00FF);  // Vibrant Magenta

  // ── Cairo Metro individual line colors ──
  static const metroLine1 = Color(0xFFFF4444);       // Red
  static const metroLine2 = Color(0xFFFFAA00);       // Orange/Amber
  static const metroLine3 = Color(0xFF00E5FF);       // Electric Blue (matches system)

  // ── Status Semantic Colors ──
  static const statusOperational = Color(0xFF00FF94); // Success Green
  static const statusTrial = Color(0xFFFFB800);       // Warning Amber
  static const statusConstruction = Color(0xFF64748B);// Neutral Gray

  // ── Special ──
  static const bgMidnight = Color(0xFF0B0E14);
  static const surfaceGlass = Color(0x14FFFFFF);      // 8% white opacity
  static const surfaceGlassHeavy = Color(0x29FFFFFF); // 16% white opacity

  // ── Light Mode Overrides ──
  static const lightSurface = Color(0xFFF5F7F8);
  static const lightSurfaceContainer = Color(0xFFFFFFFF);
  static const lightSurfaceContainerHigh = Color(0xFFF0F3F4);
  static const lightOnSurface = Color(0xFF1A1C1E);
  static const lightOnSurfaceVariant = Color(0xFF44474E);
  static const lightOutline = Color(0xFF74777F);
  static const lightOutlineVariant = Color(0xFFC4C6D0);

  /// Returns the transit mode color for the given system type.
  static Color transitColor(String systemType) {
    switch (systemType.toLowerCase()) {
      case 'metro':
        return transitMetro;
      case 'lrt':
        return transitLrt;
      case 'monorail':
        return transitMonorail;
      default:
        return transitMetro;
    }
  }

  /// Returns the specific metro line color.
  static Color metroLineColor(int lineNumber) {
    switch (lineNumber) {
      case 1:
        return metroLine1;
      case 2:
        return metroLine2;
      case 3:
        return metroLine3;
      default:
        return transitMetro;
    }
  }

  /// Returns status badge color.
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'operational':
        return statusOperational;
      case 'trial':
        return statusTrial;
      case 'construction':
        return statusConstruction;
      default:
        return outline;
    }
  }
}
