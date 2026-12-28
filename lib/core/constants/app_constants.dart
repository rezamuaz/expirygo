import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const appName = 'ExpiryGo';
  static const fDroidPackageId = 'com.rezamuaz.expirygo';
  static const fdroidPackageUrl =
      'https://f-droid.org/packages/$fDroidPackageId/';
  static const defaultBatch = '1';
  static const expiryWarningDays = 7;
  static const sessionInactivityDays = 30;
  static const feedbackFormUrlId = String.fromEnvironment(
    'FEEDBACK_FORM_URL_ID',
    defaultValue: 'https://docs.google.com/forms/d/e/1FAIpQLSejp3nUUzE_3dd_dhItzF6vIFXrgLR8eQWeyl-hqNZiH32ktQ/viewform',
  );
  static const feedbackFormUrlEn = String.fromEnvironment(
    'FEEDBACK_FORM_URL_EN',
    defaultValue: 'https://docs.google.com/forms/d/e/1FAIpQLSech24TVSrqZED3k8x7xsTIt4hPSRqxBQHHbAIJT--3sv7aHg/viewform',
  );
}

class AppColors {
  static const primary = Color(0xFFC96F4A);
  static const fresh = Color(0xFF7BAE7F);
  static const accent = Color(0xFFF2B35D);
  static const background = Color(0xFFFFF6E6);
  static const surfaceLight = Color(0xFFFFFCF5);
  static const darkBackground = Color(0xFF251C17);
  static const splashStart = Color(0xFF2B211B);
  static const splashEnd = Color(0xFF4B382C);
  static const seed = primary;
  static const white = Color(0xFFFFFFFF);
  static const whiteSoft = Color(0x73FFFFFF);
  static const whiteMuted = Color(0x61FFFFFF);
  static const blackShadow = Color(0x42000000);
  static const categoryFallbackValue = 0xFFB79B7F;
  static const cozyCocoa = Color(0xFF4A3428);
  static const modernPrimary = Color(0xFF00969B);
  static const modernFresh = Color(0xFF52B700);
  static const modernAccent = Color(0xFFFF7A00);
  static const modernBackground = Color(0xFFFFFFFF);
  static const modernSurfaceLight = Color(0xFFFFFFFF);
  static const modernDarkBackground = Color(0xFF0F1A1C);
  static const modernSplashStart = Color(0xFF00252A);
  static const modernSplashEnd = Color(0xFF00474A);
  static const modernCategoryFallbackValue = 0xFF90A4AE;
  static const categoryFallback = Color(categoryFallbackValue);
}

class AppSpacing {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s28 = 28.0;
  static const s32 = 32.0;
  static const s40 = 40.0;
  static const s56 = 56.0;
  static const listBottom = 96.0;
}

class AppSizes {
  static const maxContentWidth = 420.0;
  static const tabletContentWidth = 760.0;
  static const tabletFormWidth = 640.0;
  static const onboardingMaxWidth = 560.0;
  static const splashLogo = 104.0;
  static const splashLogoIcon = 56.0;
  static const splashWordmarkWidth = 220.0;
  static const splashWordmarkHeight = 55.0;
  static const splashSlidePixels = 24.0;
  static const logo = 84.0;
  static const logoIcon = 44.0;
  static const avatarRadius = 20.0;
  static const appBarLogoHeight = 26.0;
  static const appBarWordmarkWidth = 104.0;
  static const headerIcon = 64.0;
  static const emptyStateIcon = 72.0;
  static const errorIcon = 56.0;
  static const iconSmall = 18.0;
  static const statIcon = 22.0;
  static const categoryBadge = 44.0;
  static const categoryBadgeIcon = 28.0;
  static const categoryChoiceBadge = 52.0;
  static const categoryBadgeBorder = 1.5;
  static const categoryBadgeBorderThin = 1.0;
  static const categoryBadgeRadiusScale = 0.32;
  static const categoryBadgeIconScale = 0.62;
  static const categoryEmojiScale = 0.55;
  static const categoryImagePaddingScale = 0.04;
  static const categoryDropdownIcon = 32.0;
  static const sortDropdownItemHeight = 56.0;
  static const productCardAccentWidth = 5.0;
  static const productCornerWidth = 68.0;
  static const productCornerHeight = 46.0;
  static const notificationSwitchWidth = 48.0;
  static const notificationSwitchHeight = 28.0;
  static const metaIcon = 16.0;
  static const productStatusColumnWidth = 82.0;
  static const pillMaxWidth = 160.0;
  static const topOverlayReserve = 28.0;
  static const topOverlayReserveWithStatus = 114.0;
  static const compactIconButtonSize = 28.0;
  static const bellButtonSize = 26.0;
  static const bellIconSize = 22.0;
  static const bellTiltRadians = 0.18;
  static const expiryProgressHeight = 6.0;
  static const expiryProgressThumbSize = 14.0;
  static const stitchedStrokeWidth = 1.1;
  static const stitchedDash = 5.0;
  static const stitchedGap = 4.0;
  static const productPhotoHeight = 180.0;
  static const productCardTitleFontSize = 15.0;
  static const productThumbnailWidth = 84.0;
  static const productThumbnailHeight = 84.0;
  static const productPickerDialogHeight = 300.0;
  static const inputBorderWidth = 1.6;
  static const inputBorderFocusedWidth = 2.4;
  static const cardBorderWidth = 2.0;
  static const outlinedButtonBorderWidth = 2.0;
  static const checkboxBorderWidth = 2.0;
  static const buttonElevation = 3.0;
  static const fabElevation = 5.0;
  static const dialogElevation = 6.0;
  static const cardElevation = 3.0;
  static const modernBorderWidth = 1.0;
  static const modernFocusedBorderWidth = 2.0;
  static const modernOutlinedButtonWidth = 1.4;
  static const modernFabElevation = 2.0;
  static const modernDialogElevation = 2.0;
  static const modernCardElevation = 0.0;
  static const heroBadge = 52.0;
  static const heroIcon = 30.0;
  static const distributionBarHeight = 8.0;
  static const categoryStatHeight = 96.0;
  static const categoryStatWidth = 150.0;
  static const categoryStatBadge = 36.0;
  static const categoryStatIcon = 20.0;
  static const homeSlidePixels = 12.0;
  static const onboardingIconBadge = 128.0;
  static const onboardingIcon = 64.0;
  static const onboardingDot = 8.0;
  static const onboardingDotActiveWidth = 24.0;
  static const googleIcon = 28.0;
  static const spinnerSmall = 20.0;
  static const spinnerLarge = 28.0;
  static const spinnerStroke = 2.0;
  static const splashSpinnerStroke = 3.0;
  static const buttonHeight = 52.0;
  static const navBarIconSize = 24.0;
  static const fingerprintIcon = 72.0;
}

class AppRadii {
  static const sm = 4.0;
  static const md = 14.0;
  static const lg = 24.0;
  static const xl = 28.0;
  static const pill = 999.0;
  static const input = 18.0;
}

class AppDurations {
  static const splashDelay = Duration(seconds: 2);
  static const splashAnimation = Duration(milliseconds: 700);
  static const splashTextDelay = Duration(milliseconds: 150);
  static const splashTextAnimation = Duration(milliseconds: 500);
  static const homeSectionAnimation = Duration(milliseconds: 450);
  static const homeStagger = Duration(milliseconds: 60);
  static const coachDelay = Duration(milliseconds: 900);
  static const selection = Duration(milliseconds: 150);
}

class ConstantKeys {
  static const categoryEmojiPrefix = 'emoji:';
  static const categoryImageAssets = <String, String>{
    'food': 'assets/categories/food.png',
    'drink': 'assets/categories/drink.png',
    'kitchen': 'assets/categories/kitchen.png',
    'fresh': 'assets/categories/fresh.png',
    'frozen': 'assets/categories/frozen.png',
    'baby': 'assets/categories/baby.png',
    'health': 'assets/categories/health.png',
    'cosmetic': 'assets/categories/cosmetic.png',
    'cleaning': 'assets/categories/cleaning.png',
    'pet': 'assets/categories/pet.png',
    'egg': 'assets/categories/egg.png',
    'other': 'assets/categories/other.png',
  };
  static const logoIconAsset = 'assets/images/expirygo-icon.svg';
  static const logoTextAsset = 'assets/images/expirygo-text.svg';
  static const logoIconAssetCozy = 'assets/images/expirygo-icon-cozy.svg';
  static const logoTextAssetCozy = 'assets/images/expirygo-text-cozy.svg';
  static const onboardingSeenKey = 'onboarding_seen';
  static const homeCoachSeenKey = 'home_coach_seen';
  static const themeModeKey = 'theme_mode';
  static const themeStyleKey = 'theme_style';
  static const localeKey = 'locale';
  static const dateFormatKey = 'date_format';
  static const appLockEnabledKey = 'app_lock_fingerprint_enabled';
  static const notificationChannelId = 'expirygo_reminders';
  static const notificationChannelName = 'Expiry reminders';
  static const notificationChannelDescription =
      'Reminders for expiring products';
}

class AppShapes {
  static const inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadii.input)),
    borderSide: BorderSide.none,
  );
}
