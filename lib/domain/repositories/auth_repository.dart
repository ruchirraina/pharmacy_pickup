import '../models/auth_session.dart';

/// Repository contract for mock customer authentication and session persistence.
abstract interface class AuthRepository {
  Future<AuthSession?> getSavedSession();
  Future<AuthSession> signIn({
    required String email,
    required String password,
  });
  Future<void> signOut();
}
