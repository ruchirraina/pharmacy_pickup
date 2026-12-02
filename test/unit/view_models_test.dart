import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_pickup/presentation/features/auth/view_models/auth_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/cart/view_models/cart_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/catalogue/view_models/catalogue_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/my_requests/view_models/my_requests_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/pickup_form/view_models/pickup_form_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/search/view_models/search_view_model.dart';

import '../helpers/fakes.dart';

void main() {
  group('ViewModels', () {
    test('AuthViewModel signs in, restores session, and signs out', () async {
      final repo = FakeAuthRepository();
      final vm = AuthViewModel(repo);

      await vm.restoreSession();
      expect(vm.state.isInitializing, isFalse);
      expect(vm.state.isAuthenticated, isFalse);

      final success = await vm.signIn(
        email: 'rohan@jaipur.in',
        password: 'secret1',
      );
      expect(success, isTrue);
      expect(vm.state.isAuthenticated, isTrue);
      expect(vm.state.session?.email, 'rohan@jaipur.in');

      await vm.signOut();
      expect(vm.state.isAuthenticated, isFalse);
    });

    test('CatalogueViewModel loads products, filters category, toggles layout',
        () async {
      final vm = CatalogueViewModel(FakeProductRepository());
      await vm.loadProducts();

      expect(vm.state.filteredProducts.length, 2);
      expect(vm.state.isGridView, isTrue);

      vm.selectCategory('Pain & Fever');
      expect(vm.state.filteredProducts.length, 1);
      expect(vm.state.filteredProducts.first.id, 'otc-001');

      vm.selectCategory(null);
      expect(vm.state.filteredProducts.length, 2);

      vm.toggleViewMode();
      expect(vm.state.isGridView, isFalse);
    });

    test('CatalogueViewModel refreshProducts keeps cached items on error',
        () async {
      final repo = FakeProductRepository();
      final vm = CatalogueViewModel(repo);
      await vm.loadProducts();
      expect(vm.state.filteredProducts.length, 2);

      repo.shouldThrow = true;
      final refreshed = await vm.refreshProducts();

      expect(refreshed, isFalse);
      expect(vm.state.products.hasValue, isTrue);
      expect(vm.state.filteredProducts.length, 2);
    });

    test('SearchViewModel filters by English and Hindi product names', () {
      final vm = SearchViewModel(AsyncValue.data(sampleProducts));
      expect(vm.state.results.value, isEmpty);

      vm.setQuery('paracetamol');
      expect(vm.state.results.value?.length, 1);
      expect(vm.state.results.value?.first.id, 'otc-001');

      vm.setQuery('एंटासिड');
      expect(vm.state.results.value?.length, 1);
      expect(vm.state.results.value?.first.id, 'otc-002');

      vm.clearQuery();
      expect(vm.state.results.value, isEmpty);
    });

    test('CartViewModel + PickupFormViewModel + MyRequestsViewModel flow',
        () async {
      final cartRepo = FakeCartRepository();
      final reservationRepo = FakeReservationRepository();
      final cartVm = CartViewModel(cartRepo);
      final requestsVm = MyRequestsViewModel(reservationRepo);
      final formVm = PickupFormViewModel(
        reservationRepository: reservationRepo,
        onClearCart: cartVm.clearCart,
        onRefreshRequests: requestsVm.loadReservations,
      );

      await cartVm.loadCart();
      await cartVm.addProduct(sampleProducts[0], quantity: 2);
      expect(cartVm.state.value?.length, 1);

      final created = await formVm.submitReservation(
        customerName: 'Vikram Singh',
        phoneNumber: '9829098765',
        pickupDateTime: DateTime(2026, 12, 3, 16),
        items: cartVm.state.value!,
      );

      expect(created, isNotNull);
      expect(cartVm.state.value, isEmpty);
      expect(requestsVm.state.value?.length, 1);
      expect(requestsVm.state.value?.first.customerName, 'Vikram Singh');
    });
  });
}
