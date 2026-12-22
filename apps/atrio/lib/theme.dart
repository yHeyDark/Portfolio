import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design system do Átrio (versão amarela).
/// Regra: o amarelo é sempre fundo; o texto por cima é sempre tinta.
class AC {
  static const ink = Color(0xFF14130F);
  static const bg = Color(0xFFF7F6F2);
  static const line = Color(0xFFE6E3D8);
  static const muted = Color(0xFF5B5A52);
  static const accent = Color(0xFFFFD23F);
  static const accentLight = Color(0xFFFFE27A);
  static const accentDeep = Color(0xFFF5B700);
  static const accentSoft = Color(0xFFFFF1B8);
  static const success = Color(0xFF1F8A4C);
}

TextStyle heading(double size,
        {FontWeight weight = FontWeight.w600, Color color = AC.ink}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -size * 0.035,
      height: 1.05,
    );

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: c, width: w),
      );
  return base.copyWith(
    scaffoldBackgroundColor: AC.bg,
    colorScheme: const ColorScheme.light(
      primary: AC.ink,
      onPrimary: Colors.white,
      secondary: AC.accent,
      onSecondary: AC.ink,
      surface: Colors.white,
      onSurface: AC.ink,
      outline: AC.line,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AC.ink, displayColor: AC.ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        backgroundColor: AC.ink,
        foregroundColor: Colors.white,
        textStyle:
            GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        foregroundColor: AC.ink,
        side: const BorderSide(color: AC.ink, width: 1.5),
        textStyle:
            GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AC.ink,
        minimumSize: const Size(48, 48),
        textStyle:
            GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: border(AC.line, 1),
      enabledBorder: border(AC.line, 1),
      focusedBorder: border(AC.ink, 2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AC.accent,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => GoogleFonts.inter(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? AC.ink : AC.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? AC.ink : AC.muted,
        ),
      ),
    ),
  );
}
