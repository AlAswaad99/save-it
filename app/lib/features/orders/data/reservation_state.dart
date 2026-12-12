import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/orders/data/pass_cache.dart';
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

class PickupPassMemory extends AsyncNotifier<Map<String, PickupPass>> {
  @override
  Future<Map<String, PickupPass>> build() async {
    final stored = await ref.watch(passCacheProvider).read();
    return {for (final pass in stored) pass.orderId: pass};
  }

  Future<void> remember(PickupPass pass) async {
    final current = state.value ?? await future;
    final next = {...current, pass.orderId: pass};
    final active = {
      for (final entry in next.entries)
        if (entry.value.isReserved) entry.key: entry.value,
    };
    await ref.read(passCacheProvider).write(active.values.toList());
    state = AsyncData(active);
  }

  Future<void> replaceActive(List<PickupPass> passes) async {
    final current = state.value ?? await future;
    final active = {
      for (final pass in passes)
        if (pass.isReserved)
          pass.orderId: mergePickupToken(
            pass,
            current[pass.orderId]?.pickupToken,
          ),
    };
    await ref.read(passCacheProvider).write(active.values.toList());
    state = AsyncData(active);
  }
}

final pickupPassesProvider =
    AsyncNotifierProvider<PickupPassMemory, Map<String, PickupPass>>(
      PickupPassMemory.new,
    );
