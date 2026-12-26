import 'package:google_sign_in/google_sign_in.dart';

import 'package:expirygo/core/constants/google_config.dart';

class GoogleSignInService {
  static bool _initialized = false;

  static Future<GoogleSignIn> instance() async {
    final googleSignIn = GoogleSignIn.instance;
    if (!_initialized) {
      await googleSignIn.initialize(
        clientId: GoogleConfig.clientId.isEmpty ? null : GoogleConfig.clientId,
      );
      _initialized = true;
    }
    return googleSignIn;
  }
}
