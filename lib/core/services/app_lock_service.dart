import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/app_settings_local_datasource.dart';

final biometricAuthenticatorProvider = Provider<BiometricAuthenticator>(
  (_) => LocalAuthBiometricAuthenticator(),
);

final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(
    ref.watch(appSettingsLocalDatasourceProvider),
    ref.watch(biometricAuthenticatorProvider),
  ),
);

abstract class BiometricAuthenticator {
  Future<bool> isAvailable();
  Future<bool> authenticate({required String reason});
}

class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator([LocalAuthentication? authentication])
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  @override
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _authentication.canCheckBiometrics;
      if (!canCheck) return false;
      final supported = await _authentication.isDeviceSupported();
      if (!supported) return false;
      final enrolled = await _authentication.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } on LocalAuthException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _authentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    } catch (_) {
      return false;
    }
  }
}

class AppLockService {
  AppLockService(this._settings, this._authenticator);

  final AppSettingsLocalDatasource _settings;
  final BiometricAuthenticator _authenticator;

  Future<bool> isEnabled() async {
    final value = await _settings.getValue(ConstantKeys.appLockEnabledKey);
    return value == '1';
  }

  Future<bool> isAvailable() async {
    try {
      return await _authenticator.isAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({required String reason}) async {
    try {
      return await _authenticator.authenticate(reason: reason);
    } catch (_) {
      return false;
    }
  }

  Future<bool> enable({required String reason}) async {
    if (!await isAvailable()) return false;
    if (!await authenticate(reason: reason)) return false;
    await _settings.setValue(ConstantKeys.appLockEnabledKey, '1');
    return true;
  }

  Future<void> disable() async {
    await _settings.setValue(ConstantKeys.appLockEnabledKey, '0');
  }
}
