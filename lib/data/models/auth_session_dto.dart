import '../../domain/models/auth_session.dart';

/// Data transfer object for authentication responses and local session storage.
class AuthSessionDto {
  const AuthSessionDto({
    required this.email,
    required this.token,
    required this.displayName,
    required this.signedInAt,
  });

  final String email;
  final String token;
  final String displayName;
  final DateTime signedInAt;

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    return AuthSessionDto(
      email: json['email'] as String,
      token: json['token'] as String,
      displayName: json['display_name'] as String,
      signedInAt: DateTime.parse(json['signed_at'] as String),
    );
  }

  factory AuthSessionDto.fromDomain(AuthSession session) {
    return AuthSessionDto(
      email: session.email,
      token: session.token,
      displayName: session.displayName,
      signedInAt: session.signedInAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'token': token,
      'display_name': displayName,
      'signed_at': signedInAt.toIso8601String(),
    };
  }

  AuthSession toDomain() {
    return AuthSession(
      email: email,
      token: token,
      displayName: displayName,
      signedInAt: signedInAt,
    );
  }
}
