import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/home/presentation/pages/home_page.dart';
import 'package:expirygo/features/products/presentation/pages/products_page.dart';
import 'package:expirygo/features/settings/presentation/pages/settings_page.dart';
import 'package:expirygo/features/shopping/presentation/pages/shopping_page.dart';

class AppShellPage extends ConsumerWidget {
  const AppShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final tokens = AppTheme.tokensOf(context);
    final labelStyle =
        theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600) ??
        const TextStyle();
    final navBarDecoration = NavBarDecoration(
      color: colorScheme.surfaceContainerLowest,
      border: Border(
        top: BorderSide(
          color: tokens.cardBorderColor,
          width: tokens.cardBorderWidth,
        ),
      ),
      borderRadius: BorderRadius.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s6,
      ),
    );

    ItemConfig itemConfig(IconData icon, String title) {
      return ItemConfig(
        icon: Icon(icon),
        title: title,
        activeForegroundColor: colorScheme.primary,
        inactiveForegroundColor: colorScheme.onSurfaceVariant,
        textStyle: labelStyle,
        iconSize: AppSizes.navBarIconSize,
      );
    }

    return PersistentTabView(
      backgroundColor: colorScheme.surfaceContainerLowest,
      navBarBuilder: (navBarConfig) => Style1BottomNavBar(
        navBarConfig: navBarConfig,
        navBarDecoration: navBarDecoration,
      ),
      tabs: [
        PersistentTabConfig(
          screen: const HomePage(),
          item: itemConfig(Icons.home_rounded, l10n.navHome),
        ),
        PersistentTabConfig(
          screen: const ProductsPage(),
          item: itemConfig(Icons.inventory_2_rounded, l10n.navProducts),
        ),
        PersistentTabConfig(
          screen: const ShoppingPage(),
          item: itemConfig(Icons.shopping_cart_rounded, l10n.navShopping),
        ),
        PersistentTabConfig(
          screen: const SettingsPage(),
          item: itemConfig(Icons.settings_rounded, l10n.navSettings),
        ),
      ],
    );
  }
}
