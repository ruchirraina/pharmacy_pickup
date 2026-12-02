import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/domain/repositories/product_repository.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';

/// Immutable UI state for the OTC Catalogue screen.
class CatalogueState {
  const CatalogueState({
    this.products = const AsyncValue.loading(),
    this.selectedCategory,
    this.isGridView = true,
  });

  final AsyncValue<List<Product>> products;
  final String? selectedCategory;
  final bool isGridView;

  List<Product> get filteredProducts {
    final items = products.valueOrNull ?? const [];
    if (selectedCategory == null) return items;
    return items.where((p) => p.category == selectedCategory).toList();
  }

  List<String> get availableCategories {
    final items = products.valueOrNull ?? const [];
    return items.map((p) => p.category).toSet().toList();
  }

  CatalogueState copyWith({
    AsyncValue<List<Product>>? products,
    String? selectedCategory,
    bool clearCategory = false,
    bool? isGridView,
  }) {
    return CatalogueState(
      products: products ?? this.products,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      isGridView: isGridView ?? this.isGridView,
    );
  }
}

/// ViewModel managing the OTC product catalogue, filtering, and view mode.
class CatalogueViewModel extends StateNotifier<CatalogueState> {
  CatalogueViewModel(this._productRepository) : super(const CatalogueState());

  final ProductRepository _productRepository;

  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (!state.products.hasValue) {
      state = state.copyWith(products: const AsyncValue.loading());
    }
    try {
      final items =
          await _productRepository.getProducts(forceRefresh: forceRefresh);
      if (!mounted) return;
      state = state.copyWith(products: AsyncValue.data(items));
    } catch (e, st) {
      if (!mounted) return;
      if (!state.products.hasValue) {
        state = state.copyWith(products: AsyncValue.error(e, st));
      }
    }
  }

  /// Refreshes products while keeping existing cached products visible on screen.
  ///
  /// Returns `true` when refresh succeeds, or `false` if an error occurred.
  Future<bool> refreshProducts() async {
    try {
      final items = await _productRepository.getProducts(forceRefresh: true);
      if (!mounted) return false;
      state = state.copyWith(products: AsyncValue.data(items));
      return true;
    } catch (e, st) {
      if (!mounted) return false;
      if (!state.products.hasValue) {
        state = state.copyWith(products: AsyncValue.error(e, st));
      }
      return false;
    }
  }

  void selectCategory(String? category) {
    if (category == null || category == state.selectedCategory) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void toggleViewMode() {
    state = state.copyWith(isGridView: !state.isGridView);
  }
}

final catalogueViewModelProvider =
    StateNotifierProvider<CatalogueViewModel, CatalogueState>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  final vm = CatalogueViewModel(repo);
  vm.loadProducts();
  return vm;
});
