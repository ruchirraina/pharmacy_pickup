import 'package:dio/dio.dart';

import '../models/auth_session_dto.dart';
import '../models/cart_item_dto.dart';
import '../models/product_dto.dart';
import '../models/reservation_dto.dart';
import 'mock_dio_adapter.dart';

/// Stateless HTTP service backed by Dio and [MockDioAdapter].
class PharmacyApiService {
  PharmacyApiService({Dio? dio})
      : _dio = dio ??
            (Dio(BaseOptions(baseUrl: 'https://mock.jaipurpharmacy.local'))
              ..httpClientAdapter = MockDioAdapter());

  final Dio _dio;

  Future<List<ProductDto>> fetchProducts() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/products');
    final raw = response.data?['products'] as List<dynamic>? ?? const [];
    return raw
        .map((e) => ProductDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AuthSessionDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthSessionDto.fromJson(response.data!);
  }

  Future<List<ReservationDto>> fetchReservations() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/api/v1/reservations');
    final raw = response.data?['reservations'] as List<dynamic>? ?? const [];
    return raw
        .map((e) => ReservationDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ReservationDto> createReservation({
    required String customerName,
    required String phoneNumber,
    required DateTime pickupDateTime,
    required List<CartItemDto> items,
    required double totalInr,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/reservations',
      data: {
        'customer_name': customerName,
        'phone_number': phoneNumber,
        'pickup_date_time': pickupDateTime.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'total_inr': totalInr,
      },
    );
    return ReservationDto.fromJson(
      response.data!['reservation'] as Map<String, dynamic>,
    );
  }
}
