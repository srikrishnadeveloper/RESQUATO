import 'package:flutter/material.dart';

class ResqColors {
  static const asphalt = Color(0xFF17233B);
  static const asphaltSoft = Color(0xFF263652);
  static const rescue = Color(0xFFE85D3D);
  static const amber = Color(0xFFF5B841);
  static const paper = Color(0xFFF7F3EA);
  static const card = Color(0xFFFFFDF8);
  static const ink = Color(0xFF1D2433);
  static const muted = Color(0xFF687083);
}

ThemeData buildResqTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: ResqColors.rescue,
    brightness: Brightness.light,
  ).copyWith(
    primary: ResqColors.rescue,
    secondary: ResqColors.amber,
    surface: ResqColors.card,
    onSurface: ResqColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: ResqColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: ResqColors.paper,
      foregroundColor: ResqColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: ResqColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD9D2C4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD9D2C4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ResqColors.rescue, width: 2),
      ),
      labelStyle: const TextStyle(color: ResqColors.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ResqColors.rescue,
        foregroundColor: Colors.white,
        minimumSize: const Size(88, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ResqColors.asphalt,
        minimumSize: const Size(88, 44),
        side: const BorderSide(color: Color(0xFFD5C8B4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ResqColors.asphalt),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: ResqColors.rescue,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ResqColors.card,
      selectedItemColor: ResqColors.rescue,
      unselectedItemColor: ResqColors.muted,
      type: BottomNavigationBarType.fixed,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
