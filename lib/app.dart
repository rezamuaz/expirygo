import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';

import 'core/l10n/l10n.dart';
import 'core/l10n/locale_controller.dart';
import 'core/services/in_app_review_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/theme_style_controller.dart';
import 'core/utils/date_format_controller.dart';
import 'features/auth/presentation/pages/splash_page.dart';

class ExpiryGoApp extends ConsumerStatefulWidget {
  const ExpiryGoApp({super.key});

  @override
  ConsumerState<ExpiryGoApp> createState() => _ExpiryGoAppState();
}

class _ExpiryGoAppState extends ConsumerState<ExpiryGoApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      unawaited(ref.read(localeControllerProvider.notifier).load());
      unawaited(ref.read(themeControllerProvider.notifier).load());
      unawaited(ref.read(themeStyleControllerProvider.notifier).load());
      unawaited(ref.read(dateFormatControllerProvider.notifier).load());
      try {
        await ref.read(inAppReviewServiceProvider).monitor();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final themeStyle = ref.watch(themeStyleControllerProvider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.forStyle(themeStyle, Brightness.light),
      darkTheme: AppTheme.forStyle(themeStyle, Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS) {
          return content;
        }
        return UpgradeAlert(
          navigatorKey: _navigatorKey,
          upgrader: Upgrader(
            durationUntilAlertAgain: const Duration(days: 3),
          ),
          child: content,
        );
      },
      home: const SplashPage(),
    );
  }
}
