import 'package:flutter/material.dart';

import 'colors.dart';
import 'typography.dart';
import 'dimens.dart';
import 'page_transitions.dart';

class FoodXTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: FoodXColors.flame,
      scaffoldBackgroundColor: FoodXColors.cloud,
      colorScheme: const ColorScheme.light(
        primary: FoodXColors.flame,
        secondary: FoodXColors.tangerine,
        surface: FoodXColors.white,
        error: FoodXColors.error,
        onPrimary: FoodXColors.white,
        onSecondary: FoodXColors.white,
        onSurface: FoodXColors.textPrimaryLight,
        onError: FoodXColors.white,
      ),
      textTheme: FoodXTypography.getLightTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: FoodXColors.cloud,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: FoodXColors.textPrimaryLight),
        titleTextStyle: FoodXTypography.getLightTextTheme().titleLarge,
      ),
      cardTheme: CardThemeData(
        color: FoodXColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FoodXColors.flame,
          foregroundColor: FoodXColors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, FoodXDimens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          ),
          textStyle: FoodXTypography.getLightTextTheme().labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FoodXColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FoodXDimens.md,
          vertical: FoodXDimens.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.flame, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.error),
        ),
        hintStyle: FoodXTypography.getLightTextTheme().bodyMedium?.copyWith(
          color: FoodXColors.textMutedLight,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: FoodXColors.white,
        selectedItemColor: FoodXColors.flame,
        unselectedItemColor: FoodXColors.textMutedLight,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      pageTransitionsTheme: FoodXPageTransitions.theme,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: FoodXColors.flame,
      scaffoldBackgroundColor: FoodXColors.black,
      colorScheme: const ColorScheme.dark(
        primary: FoodXColors.flame,
        secondary: FoodXColors.tangerine,
        surface: FoodXColors.darkCard,
        error: FoodXColors.error,
        onPrimary: FoodXColors.white,
        onSecondary: FoodXColors.white,
        onSurface: FoodXColors.textPrimaryDark,
        onError: FoodXColors.white,
      ),
      textTheme: FoodXTypography.getDarkTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: FoodXColors.black,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: FoodXColors.textPrimaryDark),
        titleTextStyle: FoodXTypography.getDarkTextTheme().titleLarge,
      ),
      cardTheme: CardThemeData(
        color: FoodXColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FoodXColors.flame,
          foregroundColor: FoodXColors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, FoodXDimens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          ),
          textStyle: FoodXTypography.getDarkTextTheme().labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FoodXColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FoodXDimens.md,
          vertical: FoodXDimens.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.flame, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          borderSide: const BorderSide(color: FoodXColors.error),
        ),
        hintStyle: FoodXTypography.getDarkTextTheme().bodyMedium?.copyWith(
          color: FoodXColors.textSecondaryDark,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: FoodXColors.darkCard,
        selectedItemColor: FoodXColors.flame,
        unselectedItemColor: FoodXColors.textSecondaryDark,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      pageTransitionsTheme: FoodXPageTransitions.theme,
    );
  }
}
