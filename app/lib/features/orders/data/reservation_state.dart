import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

class StockIssueController extends Notifier<StockIssue?> {
  @override
  StockIssue? build() => null;

  void show(StockIssue issue) => state = issue;

  void clear() => state = null;
}

final stockIssueProvider = NotifierProvider<StockIssueController, StockIssue?>(
  StockIssueController.new,
);

/// Support email when SI002 has paused reservations. Null while the customer
/// can still reserve. An empty string means paused with no address in the detail.
class ReservationPause extends Notifier<String?> {
  @override
  String? build() => null;

  void pause(String? supportEmail) => state = supportEmail ?? '';

  void clear() => state = null;
}

final reservationPauseProvider = NotifierProvider<ReservationPause, String?>(
  ReservationPause.new,
);

class HeldReservation extends Notifier<Reservation?> {
  @override
  Reservation? build() => null;

  void save(Reservation reservation) => state = reservation;
}

final heldReservationProvider = NotifierProvider<HeldReservation, Reservation?>(
  HeldReservation.new,
);

class PickupPassMemory extends Notifier<Map<String, PickupPass>> {
  @override
  Map<String, PickupPass> build() => {};

  void remember(PickupPass pass) {
    state = {...state, pass.orderId: pass};
  }
}

final pickupPassesProvider =
    NotifierProvider<PickupPassMemory, Map<String, PickupPass>>(
      PickupPassMemory.new,
    );
