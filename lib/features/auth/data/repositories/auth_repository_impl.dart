import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/services/google_sign_in_service.dart';
import 'package:expirygo/features/auth/data/auth_config.dart';
import 'package:expirygo/features/auth/data/datasources/auth_session_local_datasource.dart';
import 'package:expirygo/features/auth/data/datasources/user_local_datasource.dart';
import 'package:expirygo/core/services/password_hasher.dart';
import 'package:expirygo/features/auth/domain/entities/auth_session.dart';
import 'package:expirygo/features/auth/domain/errors/auth_exceptions.dart';
import 'package:expirygo/features/auth/domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(userLocalDatasourceProvider),
    ref.watch(authSessionLocalDatasourceProvider),
    const PasswordHasher(),
    const FlutterAppAuth(),
  ),
);

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._users,
    this._sessions,
    this._passwordHasher, [
    this._appAuth = const FlutterAppAuth(),
  ]);

  final UserLocalDatasource _users;
  final AuthSessionLocalDatasource _sessions;
  final PasswordHasher _passwordHasher;
  final FlutterAppAuth _appAuth;

  @override
  Future<AuthSession> signInWithProton() async {
    if (AuthConfig.clientId.isEmpty || AuthConfig.discoveryUrl.isEmpty) {
      throw StateError(
        'Proton OAuth is not configured. Set PROTON_CLIENT_ID and '
        'PROTON_DISCOVERY_URL with --dart-define.',
      );
    }

    final response = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        AuthConfig.clientId,
        AuthConfig.redirectUrl,
        discoveryUrl: AuthConfig.discoveryUrl,
        scopes: AuthConfig.scopes,
        promptValues: const ['login'],
      ),
    );

    return AuthSession(
      accessToken: response.accessToken,
      idToken: response.idToken,
      expiresAt: response.accessTokenExpirationDateTime,
    );
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    final googleSignIn = await GoogleSignInService.instance();
    final account = await googleSignIn.authenticate();

    return AuthSession(idToken: account.authentication.idToken);
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final user = await _users.findByEmail(normalizedEmail);
    if (user == null) {
      throw UserNotFoundException(normalizedEmail);
    }

    final valid = _passwordHasher.verify(
      password,
      salt: user.passwordSalt,
      expectedHash: user.passwordHash,
    );
    if (!valid) {
      throw const InvalidCredentialsException();
    }

    await _sessions.saveSession(user.email);
    return AuthSession(email: user.email);
  }

  @override
  Future<AuthSession> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final existing = await _users.findByEmail(normalizedEmail);
    if (existing != null) {
      throw EmailAlreadyRegisteredException(normalizedEmail);
    }

    final salt = _passwordHasher.generateSalt();
    final hash = _passwordHasher.hash(password, salt);
    final user = await _users.createUser(
      email: normalizedEmail,
      passwordHash: hash,
      passwordSalt: salt,
      createdAt: DateTime.now(),
    );

    await _sessions.saveSession(user.email);
    return AuthSession(email: user.email);
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final email = await _sessions.restoreSession(
      maxInactivity: const Duration(days: AppConstants.sessionInactivityDays),
    );
    if (email == null) return null;
    return AuthSession(email: email);
  }

  @override
  Future<void> touchSession() => _sessions.touchSession();

  @override
  Future<void> clearSession() => _sessions.clearSession();

  String _normalizeEmail(String email) => email.trim().toLowerCase();
}
