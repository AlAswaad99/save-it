import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/orders/application/orders_controller.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';

final orderDetailProvider = Provider.autoDispose.family((
  Ref ref,
  String orderId,
) {
  final orders = ref.watch(customerOrdersProvider);
  final active = orders.asData?.value.find(orderId);
  final server =
      active ??
      (orders.hasValue
          ? ref.watch(finishedOrderProvider(orderId)).asData?.value
          : null);
  final cached = ref.watch(pickupPassesProvider).asData?.value[orderId];
  final online = ref.watch(onlineProvider).asData?.value ?? true;

  final pass = server == null
      ? cached
      : server.isReserved
      ? mergePickupToken(server.toPass(), cached?.pickupToken)
      : null;
  return (orders: orders, server: server, pass: pass, online: online);
});

final windowEndProvider = Provider.autoDispose
    .family<void, ({DateTime end, DateTime Function()? serverTime})>((
      ref,
      view,
    ) {
      final now = view.serverTime?.call() ?? ref.read(clockProvider)();
      final left = view.end.difference(now);
      if (left <= Duration.zero) return;
      final timer = Timer(left, () {
        ref.invalidate(customerOrdersProvider);
        ref.invalidate(finishedOrderProvider);
        ref.invalidate(pastOrdersProvider);
      });
      ref.onDispose(timer.cancel);
    });

final minuteTickProvider = StreamProvider.autoDispose(
  (ref) => Stream<int>.periodic(const Duration(minutes: 1), (tick) => tick),
);
