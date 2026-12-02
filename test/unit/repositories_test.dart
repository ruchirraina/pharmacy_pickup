import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_pickup/data/repositories/auth_repository_impl.dart';
import 'package:pharmacy_pickup/data/repositories/cart_repository_impl.dart';
import 'package:pharmacy_pickup/data/repositories/product_repository_impl.dart';
import 'package:pharmacy_pickup/data/repositories/reservation_repository_impl.dart';
import 'package:pharmacy_pickup/data/services/local_database_service.dart';
import 'package:pharmacy_pickup/data/services/mock_dio_adapter.dart';
import 'package:pharmacy_pickup/data/services/pharmacy_api_service.dart';
import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fakes.dart';

void main() {
  sqfliteFfiInit();

  late MockDioAdapter adapter;
  late PharmacyApiService apiService;
  late LocalDatabaseService localDb;

  setUp(() async {
    adapter = MockDioAdapter(simulatedDelay: Duration.zero);
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.jaipurpharmacy.local'))
      ..httpClientAdapter = adapter;
    apiService = PharmacyApiService(dio: dio);
    localDb = LocalDatabaseService(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await localDb.close();
  });

  group('ProductRepositoryImpl + SQLite cache', () {
    test('fetches products from MockDioAdapter and serves SQLite cache offline',
        () async {
      final repo = ProductRepositoryImpl(
        apiService: apiService,
        localDatabaseService: localDb,
      );

      final onlineProducts = await repo.getProducts();
      expect(onlineProducts.length, 10);

      // Simulate offline mode and confirm SQLite fallback works.
      adapter.simulateOffline = true;
      final offlineProducts = await repo.getProducts();
      expect(offlineProducts, equals(onlineProducts));
    });

    test('throws when offline and cache is empty', () async {
      adapter.simulateOffline = true;
      final repo = ProductRepositoryImpl(
        apiService: apiService,
        localDatabaseService: localDb,
      );

      expect(repo.getProducts(), throwsA(isA<DioException>()));
    });
  });

  group('CartRepositoryImpl + SQLite persistence', () {
    test('adds, updates, and removes cart items in SQLite', () async {
      final repo = CartRepositoryImpl(localDatabaseService: localDb);
      final paracetamol = sampleProducts[0];
      final antacid = sampleProducts[1];

      await repo.addProduct(paracetamol, quantity: 2);
      await repo.addProduct(paracetamol, quantity: 1);
      await repo.addProduct(antacid);

      var items = await repo.getCartItems();
      expect(items.length, 2);
      expect(
        items.firstWhere((i) => i.product.id == paracetamol.id).quantity,
        3,
      );

      await repo.updateQuantity(paracetamol.id, 5);
      items = await repo.getCartItems();
      expect(
        items.firstWhere((i) => i.product.id == paracetamol.id).quantity,
        5,
      );

      await repo.removeItem(antacid.id);
      items = await repo.getCartItems();
      expect(items.length, 1);

      await repo.clearCart();
      expect(await repo.getCartItems(), isEmpty);
    });
  });

  group('AuthRepositoryImpl + SQLite session', () {
    test('signs in, persists session, and signs out', () async {
      final repo = AuthRepositoryImpl(
        apiService: apiService,
        localDatabaseService: localDb,
      );

      expect(await repo.getSavedSession(), isNull);

      final session = await repo.signIn(
        email: 'asha@jaipur.in',
        password: 'password123',
      );
      expect(session.email, 'asha@jaipur.in');

      final restored = await repo.getSavedSession();
      expect(restored?.email, 'asha@jaipur.in');

      await repo.signOut();
      expect(await repo.getSavedSession(), isNull);
    });

    test('rejects short password with DioException', () async {
      final repo = AuthRepositoryImpl(
        apiService: apiService,
        localDatabaseService: localDb,
      );

      expect(
        repo.signIn(email: 'asha@jaipur.in', password: '123'),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('ReservationRepositoryImpl', () {
    test('submits reservation and returns cached list even offline', () async {
      final repo = ReservationRepositoryImpl(
        apiService: apiService,
        localDatabaseService: localDb,
      );

      final created = await repo.submitReservation(
        customerName: 'Meera Rathore',
        phoneNumber: '9829011223',
        pickupDateTime: DateTime(2026, 12, 3, 18, 0),
        items: [CartItem(product: sampleProducts.first, quantity: 2)],
      );

      expect(created.id, 'JPR-1001');
      expect(created.totalInr, 64.0);

      adapter.simulateOffline = true;
      final cachedList = await repo.getReservations();
      expect(cachedList.length, 1);
      expect(cachedList.first.customerName, 'Meera Rathore');
    });
  });
}
