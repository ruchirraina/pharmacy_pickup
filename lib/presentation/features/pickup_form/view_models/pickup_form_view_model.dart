import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/domain/models/pickup_reservation.dart';
import 'package:pharmacy_pickup/domain/repositories/reservation_repository.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';
import 'package:pharmacy_pickup/presentation/features/cart/view_models/cart_view_model.dart';
import 'package:pharmacy_pickup/presentation/features/my_requests/view_models/my_requests_view_model.dart';

/// ViewModel handling validation and submission of the pickup reservation form.
class PickupFormViewModel
    extends StateNotifier<AsyncValue<PickupReservation?>> {
  PickupFormViewModel({
    required this._reservationRepository,
    required this._onClearCart,
    required this._onRefreshRequests,
  }) : super(const AsyncValue.data(null));

  final ReservationRepository _reservationRepository;
  final Future<void> Function() _onClearCart;
  final Future<void> Function() _onRefreshRequests;

  Future<PickupReservation?> submitReservation({
    required String customerName,
    required String phoneNumber,
    required DateTime pickupDateTime,
    required List<CartItem> items,
  }) async {
    state = const AsyncValue.loading();
    try {
      final reservation = await _reservationRepository.submitReservation(
        customerName: customerName.trim(),
        phoneNumber: phoneNumber.trim(),
        pickupDateTime: pickupDateTime,
        items: items,
      );
      await _onClearCart();
      await _onRefreshRequests();
      state = AsyncValue.data(reservation);
      return reservation;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final pickupFormViewModelProvider = StateNotifierProvider.autoDispose<
    PickupFormViewModel, AsyncValue<PickupReservation?>>((ref) {
  return PickupFormViewModel(
    reservationRepository: ref.watch(reservationRepositoryProvider),
    onClearCart: () => ref.read(cartViewModelProvider.notifier).clearCart(),
    onRefreshRequests: () =>
        ref.read(myRequestsViewModelProvider.notifier).loadReservations(),
  );
});
