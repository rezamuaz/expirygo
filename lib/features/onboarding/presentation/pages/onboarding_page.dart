import 'package:animate_do/animate_do.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/features/auth/presentation/pages/login_page.dart';
import 'package:expirygo/features/onboarding/data/onboarding_local_datasource.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingLocalDatasourceProvider).markSeen();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  void _next(int lastIndex) {
    if (_currentPage == lastIndex) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: AppDurations.splashTextAnimation,
      curve: Curves.easeOutCubic,
    );
  }

  void _previous() {
    _pageController.previousPage(
      duration: AppDurations.splashTextAnimation,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final animate = !MediaQuery.of(context).disableAnimations;

    final slides = <_OnboardingSlideData>[
      _OnboardingSlideData(
        icon: Icons.inventory_2_rounded,
        title: l10n.onboardingTitle1,
        body: l10n.onboardingBody1,
      ),
      _OnboardingSlideData(
        icon: Icons.notifications_active_rounded,
        title: l10n.onboardingTitle2,
        body: l10n.onboardingBody2,
      ),
      _OnboardingSlideData(
        icon: Icons.import_export_rounded,
        title: l10n.onboardingTitle3,
        body: l10n.onboardingBody3,
      ),
    ];
    final lastIndex = slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: AppSizes.onboardingMaxWidth,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s8,
                    right: AppSpacing.s12,
                  ),
                  child: const LanguageToggle(),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = slides[index];
                    return FadeInUp(
                      key: ValueKey(index),
                      duration: AppDurations.homeSectionAnimation,
                      curve: Curves.easeOutCubic,
                      from: AppSizes.homeSlidePixels,
                      animate: animate,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s32,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: AppSizes.onboardingIconBadge,
                              height: AppSizes.onboardingIconBadge,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    colorScheme.primary,
                                    colorScheme.tertiary,
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: AppSpacing.s20,
                                    offset: const Offset(0, AppSpacing.s8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                slide.icon,
                                size: AppSizes.onboardingIcon,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s32),
                            Text(
                              slide.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            Text(
                              slide.body,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < slides.length; index++)
                    AnimatedContainer(
                      duration: AppDurations.selection,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                      ),
                      width: _currentPage == index
                          ? AppSizes.onboardingDotActiveWidth
                          : AppSizes.onboardingDot,
                      height: AppSizes.onboardingDot,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s20,
                  AppSpacing.s24,
                  AppSpacing.s16,
                ),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      TextButton.icon(
                        onPressed: _previous,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: Text(l10n.onboardingBack),
                      )
                    else
                      TextButton(
                        onPressed: _finish,
                        child: Text(l10n.onboardingSkip),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => _next(lastIndex),
                      child: Text(
                        _currentPage == lastIndex
                            ? l10n.onboardingGetStarted
                            : l10n.onboardingNext,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
