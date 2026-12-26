import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/core/l10n/locale_controller.dart';

class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLocale = ref.watch(localeControllerProvider);
    final l10n = context.l10n;
    final selectedValue = selectedLocale?.languageCode ?? 'system';

    return PopupMenuButton<String>(
      tooltip: l10n.changeLanguage,
      initialValue: selectedValue,
      onSelected: (value) {
        final controller = ref.read(localeControllerProvider.notifier);
        switch (value) {
          case 'en':
            controller.setLocale(const Locale('en'));
          case 'id':
            controller.setLocale(const Locale('id'));
          default:
            controller.setLocale(null);
        }
      },
      itemBuilder: (context) => [
        _item(
          value: 'system',
          label: l10n.languageSystem,
          selected: selectedValue == 'system',
        ),
        _item(
          value: 'en',
          label: l10n.languageEnglish,
          selected: selectedValue == 'en',
        ),
        _item(
          value: 'id',
          label: l10n.languageIndonesian,
          selected: selectedValue == 'id',
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, size: AppSizes.iconSmall),
            const SizedBox(width: AppSpacing.s4),
            Text(
              selectedLocale == null
                  ? l10n.languageAuto
                  : selectedLocale.languageCode.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _item({
    required String value,
    required String label,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (selected)
            const Icon(Icons.check_rounded, size: AppSizes.iconSmall),
        ],
      ),
    );
  }
}
