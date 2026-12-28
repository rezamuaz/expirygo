import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';

enum AppThemeStyle { cozy, modern }

class AppPalette {
  const AppPalette({
    required this.primary,
    required this.fresh,
    required this.accent,
    required this.background,
    required this.surfaceLight,
    required this.darkBackground,
    required this.splashStart,
    required this.splashEnd,
    required this.categoryFallbackValue,
  });

  final Color primary;
  final Color fresh;
  final Color accent;
  final Color background;
  final Color surfaceLight;
  final Color darkBackground;
  final Color splashStart;
  final Color splashEnd;
  final int categoryFallbackValue;
}

class AppPalettes {
  static const cozy = AppPalette(
    primary: AppColors.primary,
    fresh: AppColors.fresh,
    accent: AppColors.accent,
    background: AppColors.background,
    surfaceLight: AppColors.surfaceLight,
    darkBackground: AppColors.darkBackground,
    splashStart: AppColors.splashStart,
    splashEnd: AppColors.splashEnd,
    categoryFallbackValue: AppColors.categoryFallbackValue,
  );

  static const modern = AppPalette(
    primary: AppColors.modernPrimary,
    fresh: AppColors.modernFresh,
    accent: AppColors.modernAccent,
    background: AppColors.modernBackground,
    surfaceLight: AppColors.modernSurfaceLight,
    darkBackground: AppColors.modernDarkBackground,
    splashStart: AppColors.modernSplashStart,
    splashEnd: AppColors.modernSplashEnd,
    categoryFallbackValue: AppColors.modernCategoryFallbackValue,
  );

  static AppPalette forStyle(AppThemeStyle style) {
    return switch (style) {
      AppThemeStyle.cozy => cozy,
      AppThemeStyle.modern => modern,
    };
  }
}
