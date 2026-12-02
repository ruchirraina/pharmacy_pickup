import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/presentation/features/catalogue/view_models/catalogue_view_model.dart';

/// Immutable UI state for product search.
class SearchState {
  const SearchState({
    this.query = '',
    this.results = const AsyncValue.data([]),
  });

  final String query;
  final AsyncValue<List<Product>> results;

  SearchState copyWith({
    String? query,
    AsyncValue<List<Product>>? results,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
    );
  }
}

/// ViewModel filtering catalogue products by name, Hindi name, or category.
class SearchViewModel extends StateNotifier<SearchState> {
  SearchViewModel(this._allProducts) : super(const SearchState()) {
    _applyFilter();
  }

  AsyncValue<List<Product>> _allProducts;

  void updateSource(AsyncValue<List<Product>> products) {
    _allProducts = products;
    _applyFilter();
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
    _applyFilter();
  }

  void clearQuery() {
    setQuery('');
  }

  void _applyFilter() {
    final trimmed = state.query.trim().toLowerCase();
    final filtered = _allProducts.whenData((items) {
      if (trimmed.isEmpty) return <Product>[];
      return items.where((product) {
        return product.name.toLowerCase().contains(trimmed) ||
            product.nameHi.toLowerCase().contains(trimmed) ||
            product.category.toLowerCase().contains(trimmed) ||
            product.categoryHi.toLowerCase().contains(trimmed);
      }).toList();
    });
    state = state.copyWith(results: filtered);
  }
}

final searchViewModelProvider =
    StateNotifierProvider<SearchViewModel, SearchState>((ref) {
  final catalogueProducts = ref.watch(
    catalogueViewModelProvider.select((s) => s.products),
  );
  final vm = SearchViewModel(catalogueProducts);
  ref.listen<AsyncValue<List<Product>>>(
    catalogueViewModelProvider.select((s) => s.products),
    (_, next) => vm.updateSource(next),
  );
  return vm;
});
