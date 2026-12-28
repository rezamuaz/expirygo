import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/brand_logo.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/app_lock_service.dart';
import 'package:expirygo/features/shell/presentation/pages/app_shell_page.dart';

class LockPage extends ConsumerStatefulWidget {
  const LockPage({super.key});

  @override
  ConsumerState<LockPage> createState() => _LockPageState();
}

class _LockPageState extends ConsumerState<LockPage> {
  String? _error;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_checking || !mounted) return;
    setState(() {
      _checking = true;
      _error = null;
    });

    final service = ref.read(appLockServiceProvider);
    final available = await service.isAvailable();
    if (!mounted) return;
    if (!available) {
      setState(() {
        _checking = false;
        _error = context.l10n.fingerprintUnavailable;
      });
      return;
    }

    final authenticated = await service.authenticate(
      reason: context.l10n.fingerprintReason,
    );
    if (!mounted) return;
    if (!authenticated) {
      setState(() {
        _checking = false;
        _error = context.l10n.fingerprintFailed;
      });
      return;
    }

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AppShellPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(
                  text: false,
                  width: AppSizes.logoIcon,
                  height: AppSizes.logoIcon,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.unlockWithFingerprint,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s20),
                Icon(
                  Icons.fingerprint_rounded,
                  size: AppSizes.fingerprintIcon,
                  color: colorScheme.primary,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                FilledButton.icon(
                  onPressed: _checking ? null : _authenticate,
                  icon: _checking
                      ? const SizedBox(
                          width: AppSizes.spinnerSmall,
                          height: AppSizes.spinnerSmall,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.spinnerStroke,
                          ),
                        )
                      : const Icon(Icons.fingerprint_rounded),
                  label: Text(l10n.unlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
