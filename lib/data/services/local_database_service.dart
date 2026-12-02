import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/auth_session_dto.dart';
import '../models/cart_item_dto.dart';
import '../models/product_dto.dart';
import '../models/reservation_dto.dart';

/// SQLite storage wrapper for offline catalogue cache, persistent cart,
/// reservations cache, auth session, and user preferences.
class LocalDatabaseService {
  LocalDatabaseService({
    this._databaseFactory,
    String? databasePath,
  }) : _customDatabasePath = databasePath;

  final DatabaseFactory? _databaseFactory;
  final String? _customDatabasePath;
  Database? _db;
  Future<Database>? _openingDb;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _openingDb ??= _openDatabase();
    try {
      _db = await _openingDb!;
      return _db!;
    } finally {
      _openingDb = null;
    }
  }

  Future<Database> _openDatabase() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path = _customDatabasePath ??
        p.join(await factory.getDatabasesPath(), 'pharmacy_pickup.db');

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE products_cache (
              id TEXT PRIMARY KEY,
              json_data TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE cart_items (
              product_id TEXT PRIMARY KEY,
              product_json TEXT NOT NULL,
              quantity INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE reservations_cache (
              id TEXT PRIMARY KEY,
              json_data TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE auth_session (
              id INTEGER PRIMARY KEY CHECK (id = 1),
              json_data TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE app_preferences (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // --- Products Cache ---

  Future<void> saveProducts(List<ProductDto> products) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.delete('products_cache');
      for (final product in products) {
        await txn.insert(
          'products_cache',
          {
            'id': product.id,
            'json_data': jsonEncode(product.toJson()),
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<ProductDto>> getCachedProducts() async {
    final db = await database;
    final rows = await db.query('products_cache');
    return rows
        .map(
          (row) => ProductDto.fromJson(
            jsonDecode(row['json_data'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // --- Cart Persistence ---

  Future<List<CartItemDto>> getCartItems() async {
    final db = await database;
    final rows = await db.query('cart_items');
    return rows.map((row) {
      final product = ProductDto.fromJson(
        jsonDecode(row['product_json'] as String) as Map<String, dynamic>,
      );
      return CartItemDto(
        product: product,
        quantity: (row['quantity'] as num).toInt(),
      );
    }).toList();
  }

  Future<void> upsertCartItem(CartItemDto item) async {
    final db = await database;
    await db.insert(
      'cart_items',
      {
        'product_id': item.product.id,
        'product_json': jsonEncode(item.product.toJson()),
        'quantity': item.quantity,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCartItem(String productId) async {
    final db = await database;
    await db.delete(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart_items');
  }

  // --- Reservations Cache ---

  Future<void> saveReservation(ReservationDto reservation) async {
    final db = await database;
    await db.insert(
      'reservations_cache',
      {
        'id': reservation.id,
        'json_data': jsonEncode(reservation.toJson()),
        'created_at': reservation.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ReservationDto>> getCachedReservations() async {
    final db = await database;
    final rows = await db.query(
      'reservations_cache',
      orderBy: 'created_at DESC',
    );
    return rows
        .map(
          (row) => ReservationDto.fromJson(
            jsonDecode(row['json_data'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // --- Auth Session ---

  Future<void> saveSession(AuthSessionDto session) async {
    final db = await database;
    await db.insert(
      'auth_session',
      {
        'id': 1,
        'json_data': jsonEncode(session.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AuthSessionDto?> getSession() async {
    final db = await database;
    final rows = await db.query('auth_session', where: 'id = 1');
    if (rows.isEmpty) return null;
    return AuthSessionDto.fromJson(
      jsonDecode(rows.first['json_data'] as String) as Map<String, dynamic>,
    );
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('auth_session');
  }

  // --- App Preferences ---

  Future<void> setPreference(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getPreference(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_preferences',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }
}
