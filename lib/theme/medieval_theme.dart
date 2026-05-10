import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MedievalTheme {
  // ─── Palette ───────────────────────────────────────────────────
  static const Color bgDark       = Color(0xFF0D0A07);   // near-black parchment
  static const Color bgMid        = Color(0xFF1A1208);   // dark brown
  static const Color bgPanel      = Color(0xFF251A0E);   // panel background
  static const Color borderGold   = Color(0xFF8B6914);   // old gold border
  static const Color gold         = Color(0xFFD4A017);   // bright gold
  static const Color goldLight    = Color(0xFFF5C842);   // highlight gold
  static const Color parchment    = Color(0xFFE8D5A3);   // parchment text
  static const Color parchmentDim = Color(0xFF9A8460);   // dim text
  static const Color red          = Color(0xFF8B1A1A);   // health/danger
  static const Color redBright    = Color(0xFFCC3333);
  static const Color green        = Color(0xFF2A5C2A);   // completed/nature
  static const Color greenBright  = Color(0xFF4CAF50);
  static const Color blue         = Color(0xFF1A3A5C);   // mana/magic
  static const Color blueBright   = Color(0xFF5B9BD5);
  static const Color purple       = Color(0xFF3D1A5C);   // rare/epic
  static const Color purpleBright = Color(0xFF9B59B6);
  static const Color ember        = Color(0xFFFF6B2B);   // fire/energy

  // ─── Pixel art simulation ─────────────────────────────────────
  // Use ImageFilter.matrix or custom painter for pixelation effect

  // ─── Text Styles ──────────────────────────────────────────────
  static TextStyle get titleLarge => GoogleFonts.cinzelDecorative(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: goldLight,
    letterSpacing: 2,
    shadows: [Shadow(color: gold.withValues(alpha: 0.5), blurRadius: 12)],
  );

  static TextStyle get titleMedium => GoogleFonts.cinzel(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: gold,
    letterSpacing: 1.5,
  );

  static TextStyle get titleSmall => GoogleFonts.cinzel(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: parchment,
    letterSpacing: 1,
  );

  static TextStyle get bodyLarge => GoogleFonts.uncialAntiqua(
    fontSize: 16,
    color: parchment,
    height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.crimsonText(
    fontSize: 14,
    color: parchment,
    height: 1.4,
  );

  static TextStyle get bodySmall => GoogleFonts.crimsonText(
    fontSize: 12,
    color: parchmentDim,
    height: 1.3,
  );

  static TextStyle get label => GoogleFonts.cinzel(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: parchmentDim,
    letterSpacing: 1.5,
  );

  static TextStyle get xpText => GoogleFonts.pressStart2p(
    fontSize: 10,
    color: goldLight,
  );

  // ─── Theme Data ───────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    colorScheme: const ColorScheme.dark(
      primary: gold,
      secondary: ember,
      surface: bgPanel,
      error: redBright,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bgMid,
      elevation: 0,
      titleTextStyle: titleMedium,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: bgPanel,
        foregroundColor: gold,
        side: const BorderSide(color: borderGold, width: 1),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
    ),
  );
}

// ─── Decorations ──────────────────────────────────────────────────
class MedievalDecorations {
  static BoxDecoration get panel => BoxDecoration(
    color: MedievalTheme.bgPanel,
    border: Border.all(color: MedievalTheme.borderGold, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: MedievalTheme.gold.withValues(alpha: 0.08),
        blurRadius: 16,
        spreadRadius: 2,
      ),
    ],
  );

  static BoxDecoration get panelElevated => BoxDecoration(
    color: MedievalTheme.bgMid,
    border: Border.all(color: MedievalTheme.goldLight, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: MedievalTheme.gold.withValues(alpha: 0.2),
        blurRadius: 24,
        spreadRadius: 4,
      ),
    ],
  );

  static BoxDecoration get questCard => BoxDecoration(
    color: MedievalTheme.bgPanel,
    border: const Border(
      left: BorderSide(color: MedievalTheme.gold, width: 3),
      top: BorderSide(color: MedievalTheme.borderGold, width: 1),
      right: BorderSide(color: MedievalTheme.borderGold, width: 1),
      bottom: BorderSide(color: MedievalTheme.borderGold, width: 1),
    ),
  );

  static BoxDecoration get completedQuestCard => BoxDecoration(
    color: MedievalTheme.green.withValues(alpha: 0.15),
    border: const Border(
      left: BorderSide(color: MedievalTheme.greenBright, width: 3),
      top: BorderSide(color: MedievalTheme.green, width: 1),
      right: BorderSide(color: MedievalTheme.green, width: 1),
      bottom: BorderSide(color: MedievalTheme.green, width: 1),
    ),
  );
}
