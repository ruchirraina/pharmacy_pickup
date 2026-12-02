import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_pickup/data/models/auth_session_dto.dart';
import 'package:pharmacy_pickup/data/models/cart_item_dto.dart';
import 'package:pharmacy_pickup/data/models/product_dto.dart';
import 'package:pharmacy_pickup/data/models/reservation_dto.dart';
import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/domain/models/pickup_reservation.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';

import '../helpers/fakes.dart';

void main() {
  group('Domain & DTO Models', () {
    test('ProductDto serializes to JSON and maps back to domain Product', () {
      final original = sampleProducts.first;
      final dto = ProductDto.fromDomain(original);
      final json = dto.toJson();
      final decoded = ProductDto.fromJson(json).toDomain();

      expect(decoded, equals(original));
      expect(decoded.localizedName('en'), original.name);
      expect(decoded.localizedName('hi'), original.nameHi);
      expect(decoded.localizedCategory('hi'), original.categoryHi);
      expect(decoded.localizedDescription('hi'), original.descriptionHi);
    });

    test('CartItem computes lineTotal and round-trips via CartItemDto', () {
      final item = CartItem(product: sampleProducts.first, quantity: 3);
      expect(item.lineTotal, 96.0);

      final roundTrip =
          CartItemDto.fromJson(CartItemDto.fromDomain(item).toJson()).toDomain();
      expect(roundTrip, equals(item));
    });

    test('ReservationDto serializes items, timestamps, and status', () {
      final reservation = PickupReservation(
        id: 'JPR-1001',
        customerName: 'Aarav Sharma',
        phoneNumber: '9829012345',
        pickupDateTime: DateTime(2026, 12, 3, 17, 30),
        items: [CartItem(product: sampleProducts.first, quantity: 2)],
        totalInr: 64.0,
        status: ReservationStatus.readyForPickup,
        createdAt: DateTime(2026, 12, 2, 11, 0),
      );

      final json = ReservationDto.fromDomain(reservation).toJson();
      final decoded = ReservationDto.fromJson(json).toDomain();

      expect(decoded, equals(reservation));
      expect(decoded.totalItemCount, 2);
      expect(decoded.status, ReservationStatus.readyForPickup);
    });

    test('AuthSessionDto serializes and deserializes cleanly', () {
      final json = {
        'email': 'asha@jaipur.in',
        'token': 'mock-123',
        'display_name': 'Asha',
        'signed_at': '2026-12-02T10:30:00.000',
      };
      final session = AuthSessionDto.fromJson(json).toDomain();
      expect(session.email, 'asha@jaipur.in');
      expect(session.displayName, 'Asha');
      expect(AuthSessionDto.fromDomain(session).toJson()['token'], 'mock-123');
    });

    test('CurrencyFormatter formats Indian Rupees cleanly', () {
      expect(CurrencyFormatter.formatInr(32), '₹32');
      expect(CurrencyFormatter.formatInr(1250), '₹1,250');
      expect(CurrencyFormatter.formatInr(49.5), '₹49.50');
    });
  });
}
