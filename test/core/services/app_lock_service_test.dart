import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/core/services/app_lock_service.dart';
import 'package:expirygo/core/services/app_settings_local_datasource.dart';

class _FakeSettings extends AppSettingsLocalDatasource {
  _FakeSettings() : super(AppDatabase());

  final Map<String, String> values = {};

  @override
  Future<String?> getValue(String key) async => values[key];

  @override
  Future<void> setValue(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class _FakeAuthenticator implements BiometricAuthenticator {
  _FakeAuthenticator({this.available = true, this.succeeds = true});

  bool available;
  bool succeeds;
  int authenticateCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async {
    authenticateCalls++;
    return succeeds;
  }
}

void main() {
  test('enables fingerprint lock after successful authentication', () async {
    final settings = _FakeSettings();
    final authenticator = _FakeAuthenticator();
    final service = AppLockService(settings, authenticator);

    expect(await service.isEnabled(), isFalse);

    final enabled = await service.enable(reason: 'Unlock app');
    expect(enabled, isTrue);
    expect(await service.isEnabled(), isTrue);
    expect(authenticator.authenticateCalls, 1);

    await service.disable();
    expect(await service.isEnabled(), isFalse);
  });

  test('does not enable fingerprint lock when unavailable', () async {
    final settings = _FakeSettings();
    final authenticator = _FakeAuthenticator(available: false);
    final service = AppLockService(settings, authenticator);

    expect(await service.enable(reason: 'Unlock app'), isFalse);
    expect(await service.isEnabled(), isFalse);
    expect(authenticator.authenticateCalls, 0);
  });

  test('does not enable fingerprint lock when authentication fails', () async {
    final settings = _FakeSettings();
    final authenticator = _FakeAuthenticator(succeeds: false);
    final service = AppLockService(settings, authenticator);

    expect(await service.enable(reason: 'Unlock app'), isFalse);
    expect(await service.isEnabled(), isFalse);
    expect(authenticator.authenticateCalls, 1);
  });
}
