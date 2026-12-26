class AuthSession {
  const AuthSession({
    this.email,
    this.accessToken,
    this.idToken,
    this.expiresAt,
  });

  final String? email;
  final String? accessToken;
  final String? idToken;
  final DateTime? expiresAt;
}
