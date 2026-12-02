import '../../domain/models/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../services/local_database_service.dart';
import '../services/pharmacy_api_service.dart';

/// Product repository with SQLite offline cache fallback.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required this._apiService,
    required LocalDatabaseService localDatabaseService,
  }) : _localDb = localDatabaseService;

  final PharmacyApiService _apiService;
  final LocalDatabaseService _localDb;

  @override
  Future<List<Product>> getProducts({bool forceRefresh = false}) async {
    try {
      final remote = await _apiService.fetchProducts();
      await _localDb.saveProducts(remote);
      return remote.map((dto) => dto.toDomain()).toList();
    } catch (_) {
      final cached = await _localDb.getCachedProducts();
      if (cached.isNotEmpty) {
        return cached.map((dto) => dto.toDomain()).toList();
      }
      rethrow;
    }
  }

  @override
  Future<Product?> getProductById(String id) async {
    final cached = await _localDb.getCachedProducts();
    for (final dto in cached) {
      if (dto.id == id) {
        return dto.toDomain();
      }
    }
    final products = await getProducts();
    for (final product in products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
}
