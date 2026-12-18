import 'package:flutter/material.dart';

/// Colors used across the app.
abstract final class AppColors {
  static const primary = Color(0xFF315BCE);
  static const background = Color(0xFFF5F7FC);
  static const surface = Colors.white;
  static const ink = Color(0xFF172B4D);
  static const inkSoft = Color(0xFF243B5A);
  static const label = Color(0xFF315B9A);
  static const muted = Color(0xFF718096);
  static const faint = Color(0xFF8995A8);
  static const border = Color(0xFFE8EDF5);
  static const tint = Color(0xFFE8EEFC);

  /// Large readable words inside dialogs.
  static const word = Color(0xFF01579B);
  static const wordButton = Color(0xFFE1F5FE);
  static const selected = Color(0xFF0288D1);

  static const accent = Color(0xFFFB8C00);
  static const success = Color(0xFF43A047);
  static const error = Color(0xFFE53935);
  static const star = Color(0xFFFFEB3B);

  static const brandStart = Color(0xFF2368D8);
  static const brandEnd = Color(0xFF7048C8);

  static const brandGradient = LinearGradient(
    colors: [brandStart, brandEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Colors of the letter tiles, repeated in this order.
  static const letterTiles = [
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFF43A047),
    Color(0xFF00897B),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFFD81B60),
  ];
}

/// Spacing, radii and motion shared by all screens.
abstract final class AppStyle {
  static const radiusCard = 23.0;
  static const radiusDialog = 28.0;
  static const radiusPicture = 18.0;

  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 520);

  static const softShadow = [
    BoxShadow(
      color: Color(0x141D3557),
      blurRadius: 14,
      offset: Offset(0, 5),
    ),
  ];
}

/// The light theme of the app.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    // Pages fade and zoom softly instead of the default slide.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.label,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
