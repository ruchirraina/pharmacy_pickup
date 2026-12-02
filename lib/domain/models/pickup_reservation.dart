import 'package:flutter/foundation.dart';

import 'cart_item.dart';

/// Status of an in-store pickup reservation.
enum ReservationStatus {
  confirmed,
  readyForPickup,
}

/// Domain model for a submitted OTC in-store pickup request.
class PickupReservation {
  const PickupReservation({
    required this.id,
    required this.customerName,
    required this.phoneNumber,
    required this.pickupDateTime,
    required this.items,
    required this.totalInr,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String customerName;
  final String phoneNumber;
  final DateTime pickupDateTime;
  final List<CartItem> items;
  final double totalInr;
  final ReservationStatus status;
  final DateTime createdAt;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PickupReservation &&
        other.id == id &&
        other.customerName == customerName &&
        other.phoneNumber == phoneNumber &&
        other.pickupDateTime == pickupDateTime &&
        listEquals(other.items, items) &&
        other.totalInr == totalInr &&
        other.status == status &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        customerName,
        phoneNumber,
        pickupDateTime,
        Object.hashAll(items),
        totalInr,
        status,
        createdAt,
      );
}
