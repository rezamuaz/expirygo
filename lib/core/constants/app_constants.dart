import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const appName = 'ExpiryGo';
  static const expiryWarningDays = 7;
  static const sessionInactivityDays = 30;
  static const feedbackFormUrlId = String.fromEnvironment(
    'FEEDBACK_FORM_URL_ID',
    defaultValue:
        'https://docs.google.com/forms/d/e/1FAIpQLSejp3nUUzE_3dd_dhItzF6vIFXrgLR8eQWeyl-hqNZiH32ktQ/viewform',
  );
  static const feedbackFormUrlEn = String.fromEnvironment(
    'FEEDBACK_FORM_URL_EN',
    defaultValue:
        'https://docs.google.com/forms/d/e/1FAIpQLSech24TVSrqZED3k8x7xsTIt4hPSRqxBQHHbAIJT--3sv7aHg/viewform',
  );
}

class AppColors {
  static const primary = Color(0xFF00969B);
  static const fresh = Color(0xFF52B700);
  static const accent = Color(0xFFFF7A00);
  static const background = Color(0xFFFFFFFF);
  static const splashStart = Color(0xFF00252A);
  static const splashEnd = Color(0xFF00474A);
  static const seed = primary;
  static const white = Color(0xFFFFFFFF);
  static const whiteSoft = Color(0x73FFFFFF);
  static const whiteMuted = Color(0x61FFFFFF);
  static const blackShadow = Color(0x42000000);
  static const categoryFallbackValue = 0xFF90A4AE;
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
  static const categoryDropdownIcon = 32.0;
  static const sortDropdownItemHeight = 56.0;
  static const productCardAccentWidth = 5.0;
  static const productCornerWidth = 72.0;
  static const productCornerHeight = 52.0;
  static const notificationSwitchWidth = 52.0;
  static const notificationSwitchHeight = 30.0;
  static const productPhotoHeight = 180.0;
  static const productPhotoThumbnail = 64.0;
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
  static const logoIconAsset = 'assets/images/expirego-icon.webp';
  static const logoTextAsset = 'assets/images/expirygo-text.webp';
  static const onboardingSeenKey = 'onboarding_seen';
  static const homeCoachSeenKey = 'home_coach_seen';
  static const themeModeKey = 'theme_mode';
  static const localeKey = 'locale';
  static const dateFormatKey = 'date_format';
  static const appLockEnabledKey = 'app_lock_fingerprint_enabled';
  static const notificationChannelId = 'expirygo_reminders';
  static const notificationChannelName = 'Expiry reminders';
  static const notificationChannelDescription =
      'Reminders for expiring products';
}
