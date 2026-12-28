import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/theme/theme_style.dart';

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.style,
    required this.palette,
    required this.cardBorderWidth,
    required this.cardBorderColor,
    required this.cardRadius,
    required this.photoRadius,
    required this.cardElevation,
    required this.inputRadius,
  });

  final AppThemeStyle style;
  final AppPalette palette;
  final double cardBorderWidth;
  final Color cardBorderColor;
  final double cardRadius;
  final double photoRadius;
  final double cardElevation;
  final double inputRadius;

  @override
  AppThemeTokens copyWith({
    AppThemeStyle? style,
    AppPalette? palette,
    double? cardBorderWidth,
    Color? cardBorderColor,
    double? cardRadius,
    double? photoRadius,
    double? cardElevation,
    double? inputRadius,
  }) {
    return AppThemeTokens(
      style: style ?? this.style,
      palette: palette ?? this.palette,
      cardBorderWidth: cardBorderWidth ?? this.cardBorderWidth,
      cardBorderColor: cardBorderColor ?? this.cardBorderColor,
      cardRadius: cardRadius ?? this.cardRadius,
      photoRadius: photoRadius ?? this.photoRadius,
      cardElevation: cardElevation ?? this.cardElevation,
      inputRadius: inputRadius ?? this.inputRadius,
    );
  }

  @override
  AppThemeTokens lerp(covariant AppThemeTokens? other, double t) {
    if (other == null) return this;
    final useStart = t < 0.5;
    return AppThemeTokens(
      style: useStart ? style : other.style,
      palette: useStart ? palette : other.palette,
      cardBorderWidth: cardBorderWidth +
          (other.cardBorderWidth - cardBorderWidth) * t,
      cardBorderColor:
          Color.lerp(cardBorderColor, other.cardBorderColor, t) ??
          cardBorderColor,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      photoRadius: photoRadius + (other.photoRadius - photoRadius) * t,
      cardElevation: cardElevation + (other.cardElevation - cardElevation) * t,
      inputRadius: inputRadius + (other.inputRadius - inputRadius) * t,
    );
  }
}

class AppTheme {
  static ThemeData get light => forStyle(AppThemeStyle.cozy, Brightness.light);

  static ThemeData get dark => forStyle(AppThemeStyle.cozy, Brightness.dark);

  static AppThemeTokens tokensOf(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppThemeTokens>() ??
        AppThemeTokens(
          style: AppThemeStyle.cozy,
          palette: AppPalettes.cozy,
          cardBorderWidth: AppSizes.cardBorderWidth,
          cardBorderColor: theme.colorScheme.outline.withValues(alpha: 0.5),
          cardRadius: AppRadii.lg,
          photoRadius: AppRadii.lg,
          cardElevation: AppSizes.cardElevation,
          inputRadius: AppRadii.input,
        );
  }

  static ThemeData forStyle(AppThemeStyle style, Brightness brightness) {
    final cozy = style == AppThemeStyle.cozy;
    final palette = AppPalettes.forStyle(style);
    final generated = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
      dynamicSchemeVariant: cozy
          ? DynamicSchemeVariant.vibrant
          : DynamicSchemeVariant.tonalSpot,
    );
    final cardColor = brightness == Brightness.light
        ? palette.surfaceLight
        : generated.surfaceContainerLow;
    final colorScheme = brightness == Brightness.light
        ? generated.copyWith(
            surface: palette.background,
            surfaceContainerLowest: palette.surfaceLight,
          )
        : generated.copyWith(surface: palette.darkBackground);

    final fontFamily = cozy
        ? GoogleFonts.nunito().fontFamily
        : GoogleFonts.inter().fontFamily;
    final buttonText = cozy
        ? GoogleFonts.nunito(fontWeight: FontWeight.w800)
        : GoogleFonts.inter(fontWeight: FontWeight.w600);
    final buttonTextSoft = cozy
        ? GoogleFonts.nunito(fontWeight: FontWeight.w700)
        : GoogleFonts.inter(fontWeight: FontWeight.w600);

    final inputRadius = cozy ? AppRadii.input : AppRadii.md;
    final inputBorderWidth = cozy
        ? AppSizes.inputBorderWidth
        : AppSizes.modernBorderWidth;
    final focusedWidth = cozy
        ? AppSizes.inputBorderFocusedWidth
        : AppSizes.modernFocusedBorderWidth;
    final cardRadius = cozy ? AppRadii.lg : AppRadii.md;
    final photoRadius = cozy ? AppRadii.lg : AppRadii.md;
    final cardBorderWidth = cozy
        ? AppSizes.cardBorderWidth
        : AppSizes.modernBorderWidth;
    final cardElevation = cozy
        ? AppSizes.cardElevation
        : AppSizes.modernCardElevation;
    final cardBorderColor = cozy
        ? colorScheme.outline.withValues(alpha: 0.5)
        : colorScheme.outlineVariant;
    final cardBorder = BorderSide(
      color: cardBorderColor,
      width: cardBorderWidth,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant,
        width: inputBorderWidth,
      ),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: colorScheme.primary, width: focusedWidth),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: colorScheme.error, width: inputBorderWidth),
    );
    final focusedErrorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: colorScheme.error, width: focusedWidth),
    );
    final disabledBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        width: inputBorderWidth,
      ),
    );

    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.pill),
    );
    final buttonShape = cozy
        ? pillShape
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          );
    final dialogRadius = cozy ? AppRadii.xl : AppRadii.lg;
    final segmentShape = cozy
        ? pillShape
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          );

    final theme = ThemeData(
      colorScheme: colorScheme,
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: cardElevation,
        shadowColor: colorScheme.shadow.withValues(alpha: 0.28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: cardBorder,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14,
          vertical: AppSpacing.s14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: focusedErrorBorder,
        disabledBorder: disabledBorder,
        prefixIconColor: colorScheme.primary,
        suffixIconColor: colorScheme.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          elevation: cozy ? AppSizes.buttonElevation : 0,
          shape: buttonShape,
          textStyle: buttonText,
          side: cozy
              ? BorderSide(
                  color: colorScheme.onPrimary.withValues(alpha: 0.25),
                  width: AppSizes.outlinedButtonBorderWidth,
                )
              : null,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          backgroundColor: cardColor,
          shape: buttonShape,
          side: BorderSide(
            color: colorScheme.primary,
            width: cozy
                ? AppSizes.outlinedButtonBorderWidth
                : AppSizes.modernOutlinedButtonWidth,
          ),
          textStyle: buttonTextSoft,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s8,
          ),
          shape: buttonShape,
          textStyle: buttonTextSoft,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: cozy ? AppSizes.fabElevation : AppSizes.modernFabElevation,
        shape: cozy
            ? pillShape
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        selectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.25,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s4,
        ),
        labelStyle: buttonTextSoft.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: buttonText.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        shape: buttonShape,
        side: BorderSide(color: colorScheme.outlineVariant),
        showCheckmark: true,
        checkmarkColor: colorScheme.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outlineVariant;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return null;
        }),
        checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        side: BorderSide(
          color: colorScheme.outline,
          width: cozy ? AppSizes.checkboxBorderWidth : AppSizes.modernBorderWidth,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        elevation: cozy
            ? AppSizes.dialogElevation
            : AppSizes.modernDialogElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogRadius),
          side: cardBorder,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        contentTextStyle: buttonTextSoft.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        iconColor: colorScheme.primary,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(segmentShape),
          textStyle: WidgetStatePropertyAll(buttonTextSoft),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        textStyle: buttonTextSoft.copyWith(
          color: colorScheme.onInverseSurface,
        ),
      ),
      extensions: [
        AppThemeTokens(
          style: style,
          palette: palette,
          cardBorderWidth: cardBorderWidth,
          cardBorderColor: cardBorderColor,
          cardRadius: cardRadius,
          photoRadius: photoRadius,
          cardElevation: cardElevation,
          inputRadius: inputRadius,
        ),
      ],
    );
    return theme;
  }
}
