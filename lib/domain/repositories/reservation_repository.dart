import '../models/cart_item.dart';
import '../models/pickup_reservation.dart';

/// Repository contract for submitting and listing in-store pickup reservations.
abstract interface class ReservationRepository {
  Future<List<PickupReservation>> getReservations();
  Future<PickupReservation> submitReservation({
    required String customerName,
    required String phoneNumber,
    required DateTime pickupDateTime,
    required List<CartItem> items,
  });
}
