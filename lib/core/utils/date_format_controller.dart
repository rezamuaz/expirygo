import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/app_settings_local_datasource.dart';
import 'package:expirygo/core/utils/date_formatter.dart';

class DateFormatController extends Notifier<DateFormatStyle> {
  @override
  DateFormatStyle build() => DateFormatStyle.dmy;

  Future<void> load() async {
    try {
      final value = await ref
          .read(appSettingsLocalDatasourceProvider)
          .getValue(ConstantKeys.dateFormatKey);
      state = DateFormatter.parseStyle(value);
    } catch (_) {}
  }

  Future<void> setStyle(DateFormatStyle style) async {
    state = style;
    try {
      await ref
          .read(appSettingsLocalDatasourceProvider)
          .setValue(ConstantKeys.dateFormatKey, style.name);
    } catch (_) {}
  }
}

final dateFormatControllerProvider =
    NotifierProvider<DateFormatController, DateFormatStyle>(
  DateFormatController.new,
);
