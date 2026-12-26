import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/app_settings_local_datasource.dart';

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  Future<void> load() async {
    try {
      final code = await ref
          .read(appSettingsLocalDatasourceProvider)
          .getValue(ConstantKeys.localeKey);
      state = (code == null || code.isEmpty) ? null : Locale(code);
    } catch (_) {}
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    try {
      final settings = ref.read(appSettingsLocalDatasourceProvider);
      if (locale == null) {
        await settings.remove(ConstantKeys.localeKey);
      } else {
        await settings.setValue(
          ConstantKeys.localeKey,
          locale.languageCode,
        );
      }
    } catch (_) {}
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
