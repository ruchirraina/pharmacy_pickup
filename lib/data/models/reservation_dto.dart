import '../../domain/models/pickup_reservation.dart';
import 'cart_item_dto.dart';

/// Data transfer object for pickup reservation API payloads and cache rows.
class ReservationDto {
  const ReservationDto({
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
  final List<CartItemDto> items;
  final double totalInr;
  final String status;
  final DateTime createdAt;

  factory ReservationDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ReservationDto(
      id: json['id'] as String,
      customerName: json['customer_name'] as String,
      phoneNumber: json['phone_number'] as String,
      pickupDateTime: DateTime.parse(json['pickup_date_time'] as String),
      items: rawItems
          .map((e) => CartItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalInr: (json['total_inr'] as num).toDouble(),
      status: json['status'] as String? ?? 'confirmed',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  factory ReservationDto.fromDomain(PickupReservation reservation) {
    return ReservationDto(
      id: reservation.id,
      customerName: reservation.customerName,
      phoneNumber: reservation.phoneNumber,
      pickupDateTime: reservation.pickupDateTime,
      items: reservation.items.map(CartItemDto.fromDomain).toList(),
      totalInr: reservation.totalInr,
      status: reservation.status == ReservationStatus.readyForPickup
          ? 'ready_for_pickup'
          : 'confirmed',
      createdAt: reservation.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'phone_number': phoneNumber,
      'pickup_date_time': pickupDateTime.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'total_inr': totalInr,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  PickupReservation toDomain() {
    return PickupReservation(
      id: id,
      customerName: customerName,
      phoneNumber: phoneNumber,
      pickupDateTime: pickupDateTime,
      items: items.map((e) => e.toDomain()).toList(),
      totalInr: totalInr,
      status: status == 'ready_for_pickup'
          ? ReservationStatus.readyForPickup
          : ReservationStatus.confirmed,
      createdAt: createdAt,
    );
  }
}
