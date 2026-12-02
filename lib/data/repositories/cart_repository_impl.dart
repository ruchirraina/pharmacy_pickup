import '../../domain/models/cart_item.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../models/cart_item_dto.dart';
import '../models/product_dto.dart';
import '../services/local_database_service.dart';

/// SQLite-backed cart repository so cart contents persist across restarts and offline use.
class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required LocalDatabaseService localDatabaseService})
      : _localDb = localDatabaseService;

  final LocalDatabaseService _localDb;

  @override
  Future<List<CartItem>> getCartItems() async {
    final dtos = await _localDb.getCartItems();
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<void> addProduct(Product product, {int quantity = 1}) async {
    if (quantity <= 0) return;
    final current = await _localDb.getCartItems();
    final existing = current.where((item) => item.product.id == product.id);
    final newQuantity =
        existing.isEmpty ? quantity : existing.first.quantity + quantity;

    await _localDb.upsertCartItem(
      CartItemDto(
        product: ProductDto.fromDomain(product),
        quantity: newQuantity,
      ),
    );
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }
    final current = await _localDb.getCartItems();
    for (final item in current) {
      if (item.product.id == productId) {
        await _localDb.upsertCartItem(
          CartItemDto(product: item.product, quantity: quantity),
        );
        return;
      }
    }
  }

  @override
  Future<void> removeItem(String productId) async {
    await _localDb.deleteCartItem(productId);
  }

  @override
  Future<void> clearCart() async {
    await _localDb.clearCart();
  }
}
