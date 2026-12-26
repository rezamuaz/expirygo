import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/expiry/domain/entities/expiry_status.dart';

class ExpiryStatusChip extends StatelessWidget {
  const ExpiryStatusChip({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    final (label, background, foreground) = switch (status) {
      ExpiryStatus.expired => (
          l10n.statusExpired,
          colorScheme.errorContainer,
          colorScheme.onErrorContainer,
        ),
      ExpiryStatus.expiringSoon => (
          l10n.statusExpiringSoon,
          colorScheme.tertiaryContainer,
          colorScheme.onTertiaryContainer,
        ),
      ExpiryStatus.safe => (
          l10n.statusSafe,
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
