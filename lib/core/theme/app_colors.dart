import 'package:flutter/material.dart';

/// NEXORA GAMING colour system.
///
/// Palette: deep black canvas with neon purple, electric blue and cyan
/// accents — the classic premium-esports look.
abstract class AppColors {
  AppColors._();

  // ---- canvas ----
  static const Color background = Color(0xFF05060A);
  static const Color surface = Color(0xFF0B0E18);
  static const Color surfaceAlt = Color(0xFF10131F);
  static const Color card = Color(0xFF121622);
  static const Color cardBorder = Color(0xFF1E2433);

  // ---- neon accents ----
  static const Color neonPurple = Color(0xFFA020F0);
  static const Color electricBlue = Color(0xFF00C2FF);
  static const Color cyan = Color(0xFF19F5FF);
  static const Color magenta = Color(0xFFFF2E97);

  // ---- text ----
  static const Color textPrimary = Color(0xFFF2F6FF);
  static const Color textSecondary = Color(0xFF9AA3B8);
  static const Color textMuted = Color(0xFF6B7488);

  // ---- states ----
  static const Color success = Color(0xFF22E68B);
  static const Color warning = Color(0xFFFFC53D);
  static const Color danger = Color(0xFFFF4D6D);
  static const Color info = Color(0xFF00C2FF);

  // ---- gradients ----
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonPurple, electricBlue, cyan],
    stops: AppColors._stops,
  );

  static const LinearGradient purpleCyan = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [neonPurple, cyan],
  );

  static const LinearGradient blueCyan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, cyan],
  );

  static const LinearGradient cardSheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x14A020F0), Color(0x1400C2FF)],
  );

  static const List<double> _stops = [0.0, 0.5, 1.0];

  // ---- helpers ----
  static Color withAlpha(Color c, double a) => c.withValues(alpha: a);

  /// Subtle neon glow shadow for cards / buttons.
  static List<BoxShadow> neonGlow({
    Color color = neonPurple,
    double blur = 18,
    double spread = 0,
    double opacity = 0.35,
  }) =>
      [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: blur,
          spreadRadius: spread,
        ),
      ];
}
