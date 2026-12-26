import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/package_info_service.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expirygo/features/auth/presentation/pages/register_page.dart';
import 'package:expirygo/features/auth/presentation/widgets/auth_error_text.dart';
import 'package:expirygo/features/shell/presentation/pages/app_shell_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AppShellPage()),
      (route) => false,
    );
  }

  // Future<void> _signIn(Future<bool> Function() action) async {
  //   final success = await action();
  //   if (!success || !mounted) return;
  //   _goToHome();
  // }

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final controller = ref.read(authControllerProvider.notifier);
    final result = await controller.signInWithEmail(
      email: email,
      password: _passwordController.text,
    );
    if (!mounted) return;

    switch (result) {
      case SignInResult.success:
        _goToHome();
      case SignInResult.userNotFound:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => RegisterPage(initialEmail: email),
          ),
        );
      case SignInResult.failure:
        break;
    }
  }

  void _openRegister() {
    final email = _emailController.text.trim();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RegisterPage(
          initialEmail: email.isEmpty ? null : email,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final packageInfo = ref.watch(packageInfoProvider);
    // final authController = ref.read(authControllerProvider.notifier);

    // final isProtonLoading = authState.isLoading &&
    //     authState.loadingProvider == AuthProviderType.proton;
    // final isGoogleLoading = authState.isLoading &&
    //     authState.loadingProvider == AuthProviderType.google;
    final isEmailLoading = authState.isLoading &&
        authState.loadingProvider == AuthProviderType.email;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s24,
                  vertical: AppSpacing.s56,
                ),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: AppSizes.logo,
                        height: AppSizes.logo,
                        padding: const EdgeInsets.all(AppSpacing.s8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.blackShadow,
                              blurRadius: AppSpacing.s12,
                              offset: const Offset(0, AppSpacing.s4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          ConstantKeys.logoIconAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s28),
                      Text(
                        l10n.welcomeTitle,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        l10n.loginSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s32),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _emailController,
                              enabled: !authState.isLoading,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.emailLabel,
                                prefixIcon: const Icon(
                                  Icons.mail_outline_rounded,
                                ),
                                border: const OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty) return l10n.emailRequired;
                                if (!email.contains('@') ||
                                    !email.contains('.')) {
                                  return l10n.emailInvalid;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            TextFormField(
                              controller: _passwordController,
                              enabled: !authState.isLoading,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _signInWithEmail(),
                              decoration: InputDecoration(
                                labelText: l10n.passwordLabel,
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.passwordRequired;
                                }
                                if (value.length < 6) {
                                  return l10n.passwordTooShort;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            FilledButton.icon(
                              onPressed: authState.isLoading
                                  ? null
                                  : _signInWithEmail,
                              icon: isEmailLoading
                                  ? const SizedBox(
                                      width: AppSizes.spinnerSmall,
                                      height: AppSizes.spinnerSmall,
                                      child: CircularProgressIndicator(
                                        strokeWidth: AppSizes.spinnerStroke,
                                      ),
                                    )
                                  : const Icon(Icons.mail_lock_rounded),
                              label: Text(
                                isEmailLoading
                                    ? l10n.signingIn
                                    : l10n.signInWithEmail,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      TextButton(
                        onPressed: authState.isLoading ? null : _openRegister,
                        child: Text(l10n.createAccountPrompt),
                      ),
                      /*
                      const SizedBox(height: AppSpacing.s16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s12,
                            ),
                            child: Text(
                              l10n.orContinueWith,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      FilledButton.icon(
                        onPressed: authState.isLoading
                            ? null
                            : () => _signIn(authController.signInWithProton),
                        icon: isProtonLoading
                            ? const SizedBox(
                                width: AppSizes.spinnerSmall,
                                height: AppSizes.spinnerSmall,
                                child: CircularProgressIndicator(
                                  strokeWidth: AppSizes.spinnerStroke,
                                ),
                              )
                            : const Icon(Icons.login_rounded),
                        label: Text(
                          isProtonLoading
                              ? l10n.signingIn
                              : l10n.continueWithProton,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      OutlinedButton.icon(
                        onPressed: authState.isLoading
                            ? null
                            : () => _signIn(authController.signInWithGoogle),
                        style: OutlinedButton.styleFrom(
                          minimumSize:
                              const Size(0, AppSizes.buttonHeight),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                        ),
                        icon: isGoogleLoading
                            ? const SizedBox(
                                width: AppSizes.spinnerSmall,
                                height: AppSizes.spinnerSmall,
                                child: CircularProgressIndicator(
                                  strokeWidth: AppSizes.spinnerStroke,
                                ),
                              )
                            : const Icon(
                                Icons.g_mobiledata_rounded,
                                size: AppSizes.googleIcon,
                              ),
                        label: Text(
                          isGoogleLoading
                              ? l10n.signingIn
                              : l10n.continueWithGoogle,
                        ),
                      ),
                      */
                      AuthErrorText(state: authState),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        l10n.dataStoredOnDevice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (packageInfo.hasValue) ...[
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          l10n.appVersion(
                            formatAppVersion(packageInfo.requireValue),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              top: AppSpacing.s8,
              right: AppSpacing.s12,
              child: LanguageToggle(),
            ),
          ],
        ),
      ),
    );
  }
}
