import 'package:animate_do/animate_do.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/app_lock_service.dart';
import 'package:expirygo/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expirygo/features/auth/presentation/pages/lock_page.dart';
import 'package:expirygo/features/auth/presentation/pages/login_page.dart';
import 'package:expirygo/features/onboarding/data/onboarding_local_datasource.dart';
import 'package:expirygo/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:expirygo/features/shell/presentation/pages/app_shell_page.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _openNextPage();
  }

  Future<void> _openNextPage() async {
    await Future<void>.delayed(AppDurations.splashDelay);
    if (!mounted) return;

    final session = await ref
        .read(authControllerProvider.notifier)
        .restoreSession();
    if (!mounted) return;

    Widget nextPage;
    if (session != null) {
      var locked = false;
      try {
        locked = await ref.read(appLockServiceProvider).isEnabled();
      } catch (_) {}
      if (!mounted) return;
      nextPage = locked ? const LockPage() : const AppShellPage();
    } else {
      var seenOnboarding = true;
      try {
        seenOnboarding = await ref
            .read(onboardingLocalDatasourceProvider)
            .hasSeenOnboarding();
      } catch (_) {}
      if (!mounted) return;
      nextPage = seenOnboarding ? const LoginPage() : const OnboardingPage();
    }

    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => nextPage));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final animate = !MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.splashStart, AppColors.splashEnd],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInUp(
                duration: AppDurations.splashAnimation,
                curve: Curves.easeOutCubic,
                from: AppSizes.splashSlidePixels,
                animate: animate,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      ConstantKeys.logoIconAsset,
                      width: AppSizes.splashLogo,
                      height: AppSizes.splashLogo,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Image.asset(
                      ConstantKeys.logoTextAsset,
                      width: AppSizes.splashWordmarkWidth,
                      height: AppSizes.splashWordmarkHeight,
                      fit: BoxFit.contain,
                      semanticLabel: l10n.appTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              FadeIn(
                duration: AppDurations.splashTextAnimation,
                delay: AppDurations.splashTextDelay,
                animate: animate,
                child: Text(
                  l10n.splashTagline,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: AppColors.whiteSoft),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.s40),
              const SizedBox(
                width: AppSizes.spinnerLarge,
                height: AppSizes.spinnerLarge,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.splashSpinnerStroke,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
