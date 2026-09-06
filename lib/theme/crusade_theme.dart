import 'package:flutter/material.dart';

/// Shared colors and typography for the campaign and the tactical interface.
abstract final class CrusadeTheme {
  static const ink = Color(0xFF090E0C);
  static const panel = Color(0xFF121A16);
  static const raised = Color(0xFF1C2820);
  static const line = Color(0xFF354037);
  static const brass = Color(0xFFC5A66B);
  static const bone = Color(0xFFF0E7D2);
  static const muted = Color(0xFF9CA69B);
  static const green = Color(0xFF8DAE8A);
  static const danger = Color(0xFFDA8071);

  static TextStyle display(double size) => TextStyle(
    fontFamily: 'CrusadeSerif',
    fontSize: size,
    height: 1.1,
    letterSpacing: -0.8,
    color: bone,
  );

  static ThemeData get data => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ink,
    colorScheme: const ColorScheme.dark(
      primary: brass,
      onPrimary: ink,
      secondary: green,
      surface: panel,
      onSurface: bone,
      error: danger,
    ),
    fontFamily: 'CrusadeSans',
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: bone, height: 1.45),
      bodySmall: TextStyle(color: muted, height: 1.45),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: bone),
      labelLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
    ),
    dividerColor: line,
    appBarTheme: const AppBarTheme(
      backgroundColor: ink,
      foregroundColor: bone,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brass,
        foregroundColor: ink,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: bone,
        side: const BorderSide(color: line),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 350),
    ),
  );
}
