import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Brand (dùng chung cả 2 mode) ─────────────────────────────────────────
  static const Color primary      = Color(0xFF00A878);
  static const Color primaryDark  = Color(0xFF007A58);
  static const Color primaryLight = Color(0xFFE6F7F3);

  // ── Sensor colours (không đổi theo mode) ─────────────────────────────────
  static const Color oxyColor  = Color(0xFF00A878);
  static const Color phColor   = Color(0xFF2196F3);
  static const Color saltColor = Color(0xFFFF8C00);
  static const Color nh3Color  = Color(0xFFE53935);

  // ── Status colours ────────────────────────────────────────────────────────
  static const Color connected    = Color(0xFF00A878);
  static const Color disconnected = Color(0xFFE53935);
  static const Color connecting   = Color(0xFFFF8C00);

  // ── Light palette ─────────────────────────────────────────────────────────
  static const Color lightSurface         = Color(0xFFF5F7F6);
  static const Color lightSurfaceCard     = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF0F4F2);
  static const Color lightBorder          = Color(0xFFDDE5E2);
  static const Color lightTextPrimary     = Color(0xFF1A2E28);
  static const Color lightTextSecondary   = Color(0xFF6B8F85);

  // ── Dark palette ──────────────────────────────────────────────────────────
  static const Color darkSurface         = Color(0xFF0D1B2A);
  static const Color darkSurfaceCard     = Color(0xFF132336);
  static const Color darkSurfaceElevated = Color(0xFF1A2E44);
  static const Color darkBorder          = Color(0xFF1E3A52);
  static const Color darkTextPrimary     = Color(0xFFE8F4F0);
  static const Color darkTextSecondary   = Color(0xFF7BA8C4);

  // ── Helper: lấy màu theo mode ─────────────────────────────────────────────
  static Color surface(bool isDark) =>
      isDark ? darkSurface : lightSurface;
  static Color surfaceCard(bool isDark) =>
      isDark ? darkSurfaceCard : lightSurfaceCard;
  static Color surfaceElevated(bool isDark) =>
      isDark ? darkSurfaceElevated : lightSurfaceElevated;
  static Color border(bool isDark) =>
      isDark ? darkBorder : lightBorder;
  static Color textPrimary(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;

  // ── ThemeData ─────────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightSurface,
    colorScheme: const ColorScheme.light(
      primary: primary,
      surface: lightSurface,
      onSurface: lightTextPrimary,
    ),
    fontFamily: 'monospace',
    useMaterial3: true,
  );

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkSurface,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: darkSurface,
      onSurface: darkTextPrimary,
    ),
    fontFamily: 'monospace',
    useMaterial3: true,
  );
}