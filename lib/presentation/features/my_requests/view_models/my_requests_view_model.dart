import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/pickup_reservation.dart';
import 'package:pharmacy_pickup/domain/repositories/reservation_repository.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';

/// ViewModel loading and caching submitted in-store pickup reservations.
class MyRequestsViewModel
    extends StateNotifier<AsyncValue<List<PickupReservation>>> {
  MyRequestsViewModel(this._reservationRepository)
      : super(const AsyncValue.loading());

  final ReservationRepository _reservationRepository;

  Future<void> loadReservations() async {
    state = const AsyncValue.loading();
    try {
      final reservations = await _reservationRepository.getReservations();
      state = AsyncValue.data(reservations);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final myRequestsViewModelProvider = StateNotifierProvider<MyRequestsViewModel,
    AsyncValue<List<PickupReservation>>>((ref) {
  final repo = ref.watch(reservationRepositoryProvider);
  final vm = MyRequestsViewModel(repo);
  vm.loadReservations();
  return vm;
});
