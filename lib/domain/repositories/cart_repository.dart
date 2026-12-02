import '../models/cart_item.dart';
import '../models/product.dart';

/// Repository contract for managing the offline-persisted pickup cart.
abstract interface class CartRepository {
  Future<List<CartItem>> getCartItems();
  Future<void> addProduct(Product product, {int quantity = 1});
  Future<void> updateQuantity(String productId, int quantity);
  Future<void> removeItem(String productId);
  Future<void> clearCart();
}
