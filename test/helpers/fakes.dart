import 'package:pharmacy_pickup/domain/models/auth_session.dart';
import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/domain/models/pickup_reservation.dart';
import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/domain/repositories/auth_repository.dart';
import 'package:pharmacy_pickup/domain/repositories/cart_repository.dart';
import 'package:pharmacy_pickup/domain/repositories/product_repository.dart';
import 'package:pharmacy_pickup/domain/repositories/reservation_repository.dart';

const sampleProducts = <Product>[
  Product(
    id: 'otc-001',
    name: 'Paracetamol 500 mg Tablets',
    nameHi: 'पैरासिटामोल 500 mg टैबलेट',
    category: 'Pain & Fever',
    categoryHi: 'दर्द व बुखार',
    description: 'Standard over-the-counter tablets for mild fever.',
    descriptionHi: 'हल्के बुखार के लिए ओवर-द-काउंटर टैबलेट।',
    priceInr: 32,
    packSize: '15 tablets',
    inStock: true,
    iconName: 'medication',
  ),
  Product(
    id: 'otc-002',
    name: 'Mint Antacid Relief Gel',
    nameHi: 'पुदीना एंटासिड राहत जेल',
    category: 'Digestive Care',
    categoryHi: 'पाचन देखभाल',
    description: 'Cooling peppermint gel for acidity.',
    descriptionHi: 'एसिडिटी से राहत के लिए पुदीना जेल।',
    priceInr: 115,
    packSize: '170 ml bottle',
    inStock: true,
    iconName: 'local_drink',
  ),
];

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthSession? initialSession})
      : _session = initialSession;

  AuthSession? _session;
  int signInCallCount = 0;

  @override
  Future<AuthSession?> getSavedSession() async => _session;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    signInCallCount++;
    if (!email.contains('@') || password.length < 6) {
      throw ArgumentError('Invalid credentials');
    }
    _session = AuthSession(
      email: email,
      token: 'fake-token',
      displayName: email.split('@').first,
      signedInAt: DateTime(2026, 12, 2, 10),
    );
    return _session!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
  }
}

class FakeProductRepository implements ProductRepository {
  FakeProductRepository({List<Product>? products, this.shouldThrow = false})
      : _products = products ?? sampleProducts;

  final List<Product> _products;
  final bool shouldThrow;

  @override
  Future<List<Product>> getProducts({bool forceRefresh = false}) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }
    return _products;
  }

  @override
  Future<Product?> getProductById(String id) async {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }
}

class FakeCartRepository implements CartRepository {
  FakeCartRepository({List<CartItem>? initialItems})
      : _items = List<CartItem>.from(initialItems ?? const []);

  final List<CartItem> _items;

  @override
  Future<List<CartItem>> getCartItems() async => List.unmodifiable(_items);

  @override
  Future<void> addProduct(Product product, {int quantity = 1}) async {
    final index = _items.indexWhere((e) => e.product.id == product.id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + quantity,
      );
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }
    final index = _items.indexWhere((e) => e.product.id == productId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
    }
  }

  @override
  Future<void> removeItem(String productId) async {
    _items.removeWhere((e) => e.product.id == productId);
  }

  @override
  Future<void> clearCart() async {
    _items.clear();
  }
}

class FakeReservationRepository implements ReservationRepository {
  final List<PickupReservation> _reservations = [];

  @override
  Future<List<PickupReservation>> getReservations() async {
    return List.unmodifiable(_reservations.reversed);
  }

  @override
  Future<PickupReservation> submitReservation({
    required String customerName,
    required String phoneNumber,
    required DateTime pickupDateTime,
    required List<CartItem> items,
  }) async {
    final total = items.fold<double>(0, (sum, i) => sum + i.lineTotal);
    final created = PickupReservation(
      id: 'JPR-${1001 + _reservations.length}',
      customerName: customerName,
      phoneNumber: phoneNumber,
      pickupDateTime: pickupDateTime,
      items: List.unmodifiable(items),
      totalInr: total,
      status: ReservationStatus.confirmed,
      createdAt: DateTime(2026, 12, 2, 11),
    );
    _reservations.add(created);
    return created;
  }
}
