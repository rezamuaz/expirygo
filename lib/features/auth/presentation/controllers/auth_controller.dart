import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:expirygo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:expirygo/features/auth/domain/entities/auth_session.dart';
import 'package:expirygo/features/auth/domain/errors/auth_exceptions.dart';
import 'package:expirygo/features/auth/domain/repositories/auth_repository.dart';

enum AuthProviderType { proton, google, email }

enum SignInResult { success, userNotFound, failure }

enum AuthErrorType {
  cancelled,
  protonFailed,
  googleFailed,
  userNotFound,
  invalidCredentials,
  emailExists,
  generic,
}

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.loadingProvider,
    this.errorType,
    this.errorDetail,
    this.session,
  });

  final bool isLoading;
  final AuthProviderType? loadingProvider;
  final AuthErrorType? errorType;
  final String? errorDetail;
  final AuthSession? session;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<bool> signInWithProton() {
    return _signIn(
      AuthProviderType.proton,
      (repository) => repository.signInWithProton(),
    );
  }

  Future<bool> signInWithGoogle() {
    return _signIn(
      AuthProviderType.google,
      (repository) => repository.signInWithGoogle(),
    );
  }

  Future<SignInResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return SignInResult.failure;

    state = const AuthState(
      isLoading: true,
      loadingProvider: AuthProviderType.email,
    );
    final repository = ref.read(authRepositoryProvider);

    try {
      final session = await repository.signInWithEmail(
        email: email,
        password: password,
      );
      state = AuthState(session: session);
      return SignInResult.success;
    } on UserNotFoundException catch (error) {
      state = _errorState(error);
      return SignInResult.userNotFound;
    } catch (error) {
      state = _errorState(error);
      return SignInResult.failure;
    }
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
  }) {
    return _signIn(
      AuthProviderType.email,
      (repository) => repository.registerWithEmail(
        email: email,
        password: password,
      ),
    );
  }

  Future<AuthSession?> restoreSession() async {
    state = const AuthState(isLoading: true);
    try {
      final session =
          await ref.read(authRepositoryProvider).restoreSession();
      state = AuthState(session: session);
      return session;
    } catch (_) {
      state = const AuthState();
      return null;
    }
  }

  Future<void> touchSession() async {
    try {
      await ref.read(authRepositoryProvider).touchSession();
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).clearSession();
    } catch (_) {}
    state = const AuthState();
  }

  Future<bool> _signIn(
    AuthProviderType provider,
    Future<AuthSession> Function(AuthRepository repository) action,
  ) async {
    if (state.isLoading) return false;

    state = AuthState(isLoading: true, loadingProvider: provider);
    final repository = ref.read(authRepositoryProvider);

    try {
      final session = await action(repository);
      state = AuthState(session: session);
      return true;
    } catch (error) {
      state = _errorState(error);
      return false;
    }
  }

  AuthState _errorState(Object error) {
    if (error is FlutterAppAuthUserCancelledException) {
      return const AuthState(errorType: AuthErrorType.cancelled);
    }
    if (error is FlutterAppAuthPlatformException) {
      return const AuthState(errorType: AuthErrorType.protonFailed);
    }
    if (error is GoogleSignInException) {
      return const AuthState(errorType: AuthErrorType.googleFailed);
    }
    if (error is UserNotFoundException) {
      return AuthState(
        errorType: AuthErrorType.userNotFound,
        errorDetail: error.email,
      );
    }
    if (error is InvalidCredentialsException) {
      return const AuthState(errorType: AuthErrorType.invalidCredentials);
    }
    if (error is EmailAlreadyRegisteredException) {
      return AuthState(
        errorType: AuthErrorType.emailExists,
        errorDetail: error.email,
      );
    }
    return const AuthState(errorType: AuthErrorType.generic);
  }
}
