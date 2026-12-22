import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sem internet, toda fonte usada nas telas precisa vir dentro do app.
/// Ao usar um peso novo em lib/, acrescente-o aqui.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  for (final peso in [FontWeight.w400, FontWeight.w500, FontWeight.w600]) {
    test('Inter ${peso.value} vem no app', () async {
      await GoogleFonts.pendingFonts([GoogleFonts.inter(fontWeight: peso)]);
    });
  }
  for (final peso in [FontWeight.w300, FontWeight.w600]) {
    test('Space Grotesk ${peso.value} vem no app', () async {
      await GoogleFonts.pendingFonts(
          [GoogleFonts.spaceGrotesk(fontWeight: peso)]);
    });
  }
}
