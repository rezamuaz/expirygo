import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/core/services/password_hasher.dart';

void main() {
  const hasher = PasswordHasher(iterations: 1000);

  test('verifies the correct password', () {
    final salt = hasher.generateSalt();
    final hash = hasher.hash('secret123', salt);

    expect(hasher.verify('secret123', salt: salt, expectedHash: hash), isTrue);
    expect(hasher.verify('wrongpass', salt: salt, expectedHash: hash), isFalse);
  });

  test('same password with different salts produces different hashes', () {
    final saltA = hasher.generateSalt();
    final saltB = hasher.generateSalt();

    expect(
      hasher.hash('secret123', saltA),
      isNot(equals(hasher.hash('secret123', saltB))),
    );
  });
}
