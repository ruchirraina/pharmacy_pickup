import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/domain/repositories/cart_repository.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';

/// ViewModel managing the SQLite-persisted pickup cart.
class CartViewModel extends StateNotifier<AsyncValue<List<CartItem>>> {
  CartViewModel(this._cartRepository) : super(const AsyncValue.loading());

  final CartRepository _cartRepository;

  Future<void> loadCart() async {
    state = const AsyncValue.loading();
    try {
      final items = await _cartRepository.getCartItems();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    await _cartRepository.addProduct(product, quantity: quantity);
    final items = await _cartRepository.getCartItems();
    state = AsyncValue.data(items);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    await _cartRepository.updateQuantity(productId, quantity);
    final items = await _cartRepository.getCartItems();
    state = AsyncValue.data(items);
  }

  Future<void> removeItem(String productId) async {
    await _cartRepository.removeItem(productId);
    final items = await _cartRepository.getCartItems();
    state = AsyncValue.data(items);
  }

  Future<void> clearCart() async {
    await _cartRepository.clearCart();
    state = const AsyncValue.data([]);
  }
}

final cartViewModelProvider =
    StateNotifierProvider<CartViewModel, AsyncValue<List<CartItem>>>((ref) {
  final repo = ref.watch(cartRepositoryProvider);
  final vm = CartViewModel(repo);
  vm.loadCart();
  return vm;
});

final cartTotalInrProvider = Provider<double>((ref) {
  final items = ref.watch(cartViewModelProvider).valueOrNull ?? const [];
  return items.fold<double>(0, (sum, item) => sum + item.lineTotal);
});

final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartViewModelProvider).valueOrNull ?? const [];
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});
