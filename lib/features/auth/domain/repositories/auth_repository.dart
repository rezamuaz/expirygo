import 'package:expirygo/features/auth/domain/entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> signInWithProton();
  Future<AuthSession> signInWithGoogle();
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthSession> registerWithEmail({
    required String email,
    required String password,
  });
  Future<AuthSession?> restoreSession();
  Future<void> touchSession();
  Future<void> clearSession();
}
