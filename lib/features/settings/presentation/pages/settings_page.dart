import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/widgets/responsive_content.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/services/app_lock_service.dart';
import 'package:expirygo/core/services/package_info_service.dart';
import 'package:expirygo/core/utils/date_format_controller.dart';
import 'package:expirygo/core/utils/date_formatter.dart';
import 'package:expirygo/core/widgets/language_toggle.dart';
import 'package:expirygo/core/theme/theme_controller.dart';
import 'package:expirygo/core/theme/theme_style.dart';
import 'package:expirygo/core/theme/theme_style_controller.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/features/activity/presentation/pages/activity_history_page.dart';
import 'package:expirygo/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expirygo/features/auth/presentation/pages/login_page.dart';
import 'package:expirygo/features/categories/presentation/pages/category_page.dart';
import 'package:expirygo/features/export/presentation/pages/export_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _lockEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLockState());
  }

  Future<void> _loadLockState() async {
    try {
      final enabled = await ref.read(appLockServiceProvider).isEnabled();
      if (mounted) setState(() => _lockEnabled = enabled);
    } catch (_) {}
  }

  Future<void> _toggleLock(bool value) async {
    final l10n = context.l10n;
    final service = ref.read(appLockServiceProvider);
    if (value) {
      final available = await service.isAvailable();
      if (!mounted) return;
      if (!available) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.fingerprintUnavailable)));
        return;
      }
      final enabled = await service.enable(reason: l10n.fingerprintReason);
      if (!mounted) return;
      if (enabled) setState(() => _lockEnabled = true);
    } else {
      try {
        await service.disable();
        if (mounted) setState(() => _lockEnabled = false);
      } catch (_) {}
    }
  }

  Future<void> _openRateApp() async {
    final uri = Uri.tryParse(AppConstants.fdroidPackageUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _openFeedbackForm() async {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final rawUrl =
        (languageCode == 'id'
                ? AppConstants.feedbackFormUrlId
                : AppConstants.feedbackFormUrlEn)
            .trim();
    if (rawUrl.isEmpty || rawUrl.contains('REPLACE_WITH_YOUR')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.feedbackFormNotConfigured)));
      return;
    }
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.feedbackOpenFailed)));
      return;
    }
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.feedbackOpenFailed)));
    }
  }

  Future<void> _logout() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final userEmail = authState.session?.email ?? '-';
    final themeMode = ref.watch(themeControllerProvider);
    final themeStyle = ref.watch(themeStyleControllerProvider);
    final tokens = AppTheme.tokensOf(context);
    final dateFormatStyle = ref.watch(dateFormatControllerProvider);
    final packageInfo = ref.watch(packageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: AppSizes.tabletFormWidth,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s8,
              AppSpacing.s16,
              AppSpacing.listBottom,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s14),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  border: Border.all(
                    color: tokens.cardBorderColor,
                    width: tokens.cardBorderWidth,
                  ),
                  boxShadow: tokens.cardElevation > 0
                      ? [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.2),
                            blurRadius: AppSpacing.s10,
                            offset: const Offset(0, AppSpacing.s4),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: AppSizes.avatarRadius,
                      backgroundColor: colorScheme.primary,
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.white,
                        size: AppSizes.statIcon,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.accountSignedInAs,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            userEmail,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _logout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: AppSizes.iconSmall,
                      ),
                      label: Text(l10n.logout),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              Text(
                l10n.themeSectionTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.s10),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  ref
                      .read(themeControllerProvider.notifier)
                      .setThemeMode(selection.first);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                l10n.themeStyleLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.s10),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.themeStyleCozy),
                    selected: themeStyle == AppThemeStyle.cozy,
                    onSelected: (_) => ref
                        .read(themeStyleControllerProvider.notifier)
                        .setStyle(AppThemeStyle.cozy),
                  ),
                  ChoiceChip(
                    label: Text(l10n.themeStyleModern),
                    selected: themeStyle == AppThemeStyle.modern,
                    onSelected: (_) => ref
                        .read(themeStyleControllerProvider.notifier)
                        .setStyle(AppThemeStyle.modern),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.languageLabel),
                trailing: const LanguageToggle(),
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<DateFormatStyle>(
                initialValue: dateFormatStyle,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.dateFormatLabel),
                items: DateFormatStyle.values
                    .map(
                      (style) => DropdownMenuItem<DateFormatStyle>(
                        value: style,
                        child: Text(switch (style) {
                          DateFormatStyle.dmy => l10n.dateFormatDmy,
                          DateFormatStyle.mdy => l10n.dateFormatMdy,
                          DateFormatStyle.ymd => l10n.dateFormatYmd,
                          DateFormatStyle.dMmmYyyy => l10n.dateFormatDmmmYyyy,
                          DateFormatStyle.mmmDyyyy => l10n.dateFormatMmmDyyyy,
                        }),
                      ),
                    )
                    .toList(),
                onChanged: (style) {
                  if (style != null) {
                    ref
                        .read(dateFormatControllerProvider.notifier)
                        .setStyle(style);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.appLockTitle),
                subtitle: Text(l10n.appLockSubtitle),
                value: _lockEnabled,
                onChanged: _toggleLock,
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.category_rounded),
                title: Text(l10n.categoriesTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const CategoryPage()),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.import_export_rounded),
                title: Text(l10n.excelDataTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const ExportPage()),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded),
                title: Text(l10n.historyTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const ActivityHistoryPage(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.feedback_outlined),
                title: Text(l10n.feedbackTitle),
                subtitle: Text(l10n.feedbackSubtitle),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: _openFeedbackForm,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.star_rounded),
                title: Text(l10n.rateApp),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _openRateApp,
              ),
              if (packageInfo.hasValue) ...[
                const SizedBox(height: AppSpacing.s16),
                Center(
                  child: Text(
                    l10n.appVersion(formatAppVersion(packageInfo.requireValue)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
