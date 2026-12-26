class UserNotFoundException implements Exception {
  const UserNotFoundException(this.email);

  final String email;

  @override
  String toString() => 'No account found for $email.';
}

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();

  @override
  String toString() => 'Incorrect password. Please try again.';
}

class EmailAlreadyRegisteredException implements Exception {
  const EmailAlreadyRegisteredException(this.email);

  final String email;

  @override
  String toString() => 'An account with $email already exists.';
}
