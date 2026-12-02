import '../../domain/models/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../services/local_database_service.dart';
import '../services/pharmacy_api_service.dart';

/// SQLite-persisted mock authentication repository.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._apiService,
    required LocalDatabaseService localDatabaseService,
  }) : _localDb = localDatabaseService;

  final PharmacyApiService _apiService;
  final LocalDatabaseService _localDb;

  @override
  Future<AuthSession?> getSavedSession() async {
    final dto = await _localDb.getSession();
    return dto?.toDomain();
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final dto = await _apiService.login(email: email, password: password);
    await _localDb.saveSession(dto);
    return dto.toDomain();
  }

  @override
  Future<void> signOut() async {
    await _localDb.clearSession();
  }
}
