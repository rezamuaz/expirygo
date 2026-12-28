import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/theme/theme_style.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.foreground,
    this.onTap,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = AppTheme.tokensOf(context);
    final colorScheme = theme.colorScheme;
    final isCozyDark =
        tokens.style == AppThemeStyle.cozy &&
        theme.brightness == Brightness.dark;
    final cardBackground = isCozyDark
        ? Color.lerp(colorScheme.surfaceContainerHigh, background, 0.30)!
        : background;
    final cardBackgroundEnd = isCozyDark
        ? Color.lerp(colorScheme.surfaceContainerHigh, background, 0.16)!
        : background.withValues(alpha: 0.72);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cardBackground, cardBackgroundEnd],
          ),
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          border: Border.all(
            color: foreground.withValues(alpha: isCozyDark ? 0.14 : 0.2),
            width: tokens.cardBorderWidth,
          ),
          boxShadow: tokens.cardElevation > 0
              ? [
                  BoxShadow(
                    color: cardBackground.withValues(
                      alpha: isCozyDark ? 0.16 : 0.45,
                    ),
                    blurRadius: AppSpacing.s10,
                    offset: const Offset(0, AppSpacing.s4),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s6),
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(icon, color: foreground, size: AppSizes.statIcon),
              ),
              const SizedBox(height: AppSpacing.s10),
              Text(
                value.toString(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
