import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  const PasswordHasher({this.iterations = 20000});

  final int iterations;

  String generateSalt() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    return base64Encode(bytes);
  }

  String hash(String password, String salt) {
    final saltBytes = base64Decode(salt);
    final hmac = Hmac(sha256, utf8.encode(password));
    var block = hmac.convert([...saltBytes, 0, 0, 0, 1]).bytes;
    final derived = Uint8List.fromList(block);

    for (var i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < derived.length; j++) {
        derived[j] ^= block[j];
      }
    }

    return base64Encode(derived);
  }

  bool verify(
    String password, {
    required String salt,
    required String expectedHash,
  }) {
    final actual = hash(password, salt);
    return _constantTimeEquals(actual, expectedHash);
  }

  bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;

    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }
}
