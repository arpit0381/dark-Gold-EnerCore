import 'package:flutter/material.dart';

/// EnerCore — Entry Management System
/// Luxury dark gold color palette
class AppColors {
  AppColors._();

  // ─── Brand Gold Palette ───────────────────────────────────────────────────
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF0C040);
  static const Color goldDark = Color(0xFFA8860C);
  static const Color goldMuted = Color(0xFF8B6914);

  // ─── Primary (Gold as primary) ─────────────────────────────────────────────
  static const Color primary = gold;
  static const Color primaryDark = goldDark;
  static const Color primaryLight = goldLight;

  // ─── Dark Backgrounds ─────────────────────────────────────────────────────
  static const Color bgDeep = Color(0xFF0A0A0A); // Near black
  static const Color bgDark = Color(0xFF111111); // App scaffold
  static const Color bgCard = Color(0xFF1A1A1A); // Cards
  static const Color bgCardAlt = Color(0xFF1F1F1F); // Alternate cards
  static const Color bgElevated = Color(0xFF242424); // Elevated surfaces
  static const Color bgSurface = Color(0xFF141414);

  // For theme compat
  static const Color background = bgDark;
  static const Color surface = bgCard;
  static const Color cardColor = bgCard;
  static const Color scaffoldBackground = bgDark;

  // ─── Status Colors ────────────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0x1A4CAF50);
  static const Color error = Color(0xFFCF6679);
  static const Color errorLight = Color(0x1ACF6679);
  static const Color warning = Color(0xFFD4AF37);
  static const Color warningLight = Color(0x1AD4AF37);
  static const Color info = Color(0xFF64B5F6);
  static const Color infoLight = Color(0x1A64B5F6);

  // ─── Text Colors ──────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textHint = Color(0xFF6E6E6E);
  static const Color textGold = gold;
  static const Color textOnPrimary = Color(0xFF111111);
  static const Color textOnAccent = Color(0xFF111111);

  // ─── Borders & Dividers ───────────────────────────────────────────────────
  static const Color divider = Color(0xFF2A2A2A);
  static const Color border = Color(0xFF2E2E2E);
  static const Color borderGold = Color(0x44D4AF37);
  static const Color borderGoldBright = Color(0x88D4AF37);

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFA8860C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldShimmer = LinearGradient(
    colors: [
      Color(0xFF8B6914),
      Color(0xFFD4AF37),
      Color(0xFFF0C040),
      Color(0xFFD4AF37),
      Color(0xFF8B6914)
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1F1F1F), Color(0xFF181818)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF111111), Color(0xFF0A0A0A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient appBarGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF111111)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF2E7D32), Color(0xFF388E3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFB71C1C), Color(0xFFC62828)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFA8860C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
