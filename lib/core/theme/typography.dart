import 'package:flutter/material.dart';

import 'colors.dart';

class FoodXTypography {
  static TextTheme getLightTextTheme() {
    const base = TextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
      ),
      displayMedium: base.displayMedium?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      displaySmall: base.displaySmall?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: FoodXColors.textSecondaryLight,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: FoodXColors.textSecondaryLight,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: FoodXColors.textSecondaryLight,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: base.labelLarge?.copyWith(
        color: FoodXColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: base.labelMedium?.copyWith(
        color: FoodXColors.textMutedLight,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: base.labelSmall?.copyWith(
        color: FoodXColors.textMutedLight,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  static TextTheme getDarkTextTheme() {
    const base = TextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
      ),
      displayMedium: base.displayMedium?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      displaySmall: base.displaySmall?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: FoodXColors.textSecondaryDark,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: FoodXColors.textSecondaryDark,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: FoodXColors.textSecondaryDark,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: base.labelLarge?.copyWith(
        color: FoodXColors.textPrimaryDark,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: base.labelMedium?.copyWith(
        color: FoodXColors.textSecondaryDark,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: base.labelSmall?.copyWith(
        color: FoodXColors.textSecondaryDark,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
