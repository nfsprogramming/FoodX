import 'package:flutter/material.dart';

class FoodXColors {
  // Primary & Secondary
  static const Color flame = Color(0xFFFF3B30);
  static const Color tangerine = Color(0xFFFF6A00);

  // Backgrounds & Surfaces
  static const Color black = Color(0xFF0B0B0D);
  static const Color obsidian = Color(0xFF0B0B0D);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cloud = Color(0xFFF7F7F5);
  static const Color darkCard = Color(0xFF151518);

  // Text
  static const Color textPrimaryLight = Color(0xFF111113);
  static const Color textSecondaryLight = Color(0xFF6F7075);
  static const Color textMutedLight = Color(0xFFA3A4A8);

  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFA3A4A8);

  // Common reference for onboarding specifically
  static const Color textSecondary = Color(0xFF6F7075);

  // Borders
  static const Color border = Color(0xFFE8E8E6);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color mint = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Elite Primary
  static const Color eliteBlack = Color(0xFF070707);
  static const Color deepCharcoal = Color(0xFF101010);
  static const Color eliteSurface = Color(0xFF151515);
  static const Color softBlack = Color(0xFF1B1B1B);

  // Elite Gold
  static const Color champagneGold = Color(0xFFD6B36A);
  static const Color warmGold = Color(0xFFC9A45C);
  static const Color brightGold = Color(0xFFE8C878);
  static const Color mutedGold = Color(0xFF9F8248);

  // Elite Supporting
  static const Color eliteIvory = Color(0xFFF5F1E8);
  static const Color warmWhite = Color(0xFFFFFDF7);
  static const Color mutedIvory = Color(0xFFBDB7AA);
  static const Color deepBrown = Color(0xFF241D14);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [flame, tangerine],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
