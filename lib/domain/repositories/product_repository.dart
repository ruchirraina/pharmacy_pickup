import '../models/product.dart';

/// Repository contract for fetching and caching OTC pharmacy products.
abstract interface class ProductRepository {
  /// Fetches products from the API, falling back to SQLite cache when offline.
  Future<List<Product>> getProducts({bool forceRefresh = false});

  /// Returns a single product by [id], checking cache if needed.
  Future<Product?> getProductById(String id);
}
