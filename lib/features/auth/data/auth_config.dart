class AuthConfig {
  static const clientId = String.fromEnvironment('PROTON_CLIENT_ID');
  static const redirectUrl = String.fromEnvironment(
    'PROTON_REDIRECT_URL',
    defaultValue: 'com.rezamuaz.expirygo:/oauth2redirect',
  );
  static const discoveryUrl = String.fromEnvironment('PROTON_DISCOVERY_URL');
  static const scopes = ['openid', 'profile', 'email', 'offline_access'];
}
