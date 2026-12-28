import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/app_settings_local_datasource.dart';
import 'package:expirygo/core/theme/theme_style.dart';

class ThemeStyleController extends Notifier<AppThemeStyle> {
  @override
  AppThemeStyle build() => AppThemeStyle.cozy;

  Future<void> load() async {
    try {
      final value = await ref
          .read(appSettingsLocalDatasourceProvider)
          .getValue(ConstantKeys.themeStyleKey);
      state = AppThemeStyle.values.firstWhere(
        (style) => style.name == value,
        orElse: () => AppThemeStyle.cozy,
      );
    } catch (_) {}
  }

  Future<void> setStyle(AppThemeStyle style) async {
    state = style;
    try {
      await ref
          .read(appSettingsLocalDatasourceProvider)
          .setValue(ConstantKeys.themeStyleKey, style.name);
    } catch (_) {}
  }
}

final themeStyleControllerProvider =
    NotifierProvider<ThemeStyleController, AppThemeStyle>(
  ThemeStyleController.new,
);
