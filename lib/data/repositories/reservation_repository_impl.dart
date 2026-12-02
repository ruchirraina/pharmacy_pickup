import '../../domain/models/cart_item.dart';
import '../../domain/models/pickup_reservation.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../models/cart_item_dto.dart';
import '../services/local_database_service.dart';
import '../services/pharmacy_api_service.dart';

/// Reservation repository that submits to the mock Dio API and caches in SQLite.
class ReservationRepositoryImpl implements ReservationRepository {
  ReservationRepositoryImpl({
    required this._apiService,
    required LocalDatabaseService localDatabaseService,
  }) : _localDb = localDatabaseService;

  final PharmacyApiService _apiService;
  final LocalDatabaseService _localDb;

  @override
  Future<List<PickupReservation>> getReservations() async {
    try {
      final remote = await _apiService.fetchReservations();
      for (final dto in remote) {
        await _localDb.saveReservation(dto);
      }
      final cached = await _localDb.getCachedReservations();
      return cached.map((dto) => dto.toDomain()).toList();
    } catch (_) {
      final cached = await _localDb.getCachedReservations();
      if (cached.isNotEmpty) {
        return cached.map((dto) => dto.toDomain()).toList();
      }
      rethrow;
    }
  }

  @override
  Future<PickupReservation> submitReservation({
    required String customerName,
    required String phoneNumber,
    required DateTime pickupDateTime,
    required List<CartItem> items,
  }) async {
    final totalInr = items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    final created = await _apiService.createReservation(
      customerName: customerName,
      phoneNumber: phoneNumber,
      pickupDateTime: pickupDateTime,
      items: items.map(CartItemDto.fromDomain).toList(),
      totalInr: totalInr,
    );
    await _localDb.saveReservation(created);
    return created.toDomain();
  }
}
