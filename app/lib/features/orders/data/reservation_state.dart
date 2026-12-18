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

class PickupPassMemory extends AsyncNotifier<Map<String, PickupPass>> {
  @override
  Future<Map<String, PickupPass>> build() async {
    final stored = await ref
        .watch(passCacheProvider)
        .read()
        .catchError((Object _) => <PickupPass>[]);
    return {for (final pass in stored) pass.orderId: pass};
  }

  Future<void> remember(PickupPass pass) async {
    final cache = ref.read(passCacheProvider);
    final current = state.value ?? await future;
    if (!ref.mounted || ref.read(passCacheProvider) != cache) return;
    final next = {...current, pass.orderId: pass};
    final active = {
      for (final entry in next.entries)
        if (entry.value.isReserved) entry.key: entry.value,
    };
    if (!ref.mounted) return;
    state = AsyncData(active);
    try {
      await ref.read(passCacheProvider).write(active.values.toList());
    } catch (_) {
      // Keep the live pass usable when persistence is unavailable.
    }
  }

  Future<void> replaceActive(List<PickupPass> passes) async {
    final cache = ref.read(passCacheProvider);
    await future;
    final legacy = cache is SecurePassCache
        ? await cache
              .verifiedTokens(passes)
              .catchError((Object _) => <String, String?>{})
        : const <String, String?>{};
    if (!ref.mounted || ref.read(passCacheProvider) != cache) return;
    final current = state.value ?? {};
    final active = {
      for (final pass in passes)
        if (pass.isReserved)
          pass.orderId: mergePickupToken(
            pass,
            current[pass.orderId]?.pickupToken ?? legacy[pass.orderId],
          ),
    };
    if (!ref.mounted) return;
    state = AsyncData(active);
    try {
      await cache.write(active.values.toList());
      if (cache is SecurePassCache) await cache.finishMigration();
    } catch (_) {
      // Keep the live pass usable when persistence is unavailable.
    }
  }
}

final pickupPassesProvider =
    AsyncNotifierProvider<PickupPassMemory, Map<String, PickupPass>>(
      PickupPassMemory.new,
    );
