/// Domain model representing a signed-in demo customer session.
class AuthSession {
  const AuthSession({
    required this.email,
    required this.token,
    required this.displayName,
    required this.signedInAt,
  });

  final String email;
  final String token;
  final String displayName;
  final DateTime signedInAt;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSession &&
        other.email == email &&
        other.token == token &&
        other.displayName == displayName &&
        other.signedInAt == signedInAt;
  }

  @override
  int get hashCode => Object.hash(email, token, displayName, signedInAt);
}
