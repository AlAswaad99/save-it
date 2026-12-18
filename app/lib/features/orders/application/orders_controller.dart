import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/orders/application/reservation_state.dart';
import 'package:save_it/features/orders/data/supabase_orders_repository.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';

class CustomerOrdersController extends AsyncNotifier<CustomerOrders> {
  CustomerOrdersController({this.history = false});
  final bool history;
  Future<void> nextPage() async {
    final previous = state.asData?.value;
    if (previous == null || !previous.hasMore || previous.loadingMore) return;
    final loading = previous.copyWith(loadingMore: true, pageFailed: false);
    state = AsyncData(loading);
    try {
      final page = await ref
          .read(ordersRepositoryProvider)
          .load('past', before: previous.past.last);
      if (!ref.mounted || !identical(state.asData?.value, loading)) return;
      state = AsyncData(
        CustomerOrders(
          active: const [],
          past: [...previous.past, ...page],
          hasMore: page.length == historyPageSize,
        ),
      );
    } catch (_) {
      if (ref.mounted && identical(state.asData?.value, loading)) {
        state = AsyncData(previous.copyWith(pageFailed: true));
      }
    }
  }

  @override
  Future<CustomerOrders> build() async {
    final session = ref.watch(appSessionProvider);
    if (session.role != AppRole.customer) {
      return const CustomerOrders();
    }
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    if (!online) {
      return const CustomerOrders();
    }
    final repository = ref.watch(ordersRepositoryProvider);
    final List<CustomerOrder> active;
    if (history) {
      final page = await repository.load('past');

      return CustomerOrders(
        active: const [],
        past: page,
        hasMore: page.length == historyPageSize,
      );
    }
    try {
      active = await repository.load('active');
    } on StateError {
      return const CustomerOrders();
    }
    final orders = CustomerOrders(active: active, past: const []);
    unawaited(
      Future<void>.microtask(() async {
        if (!ref.mounted) {
          return;
        }
        await ref.read(pickupPassesProvider.notifier).replaceActive([
          for (final order in orders.active) order.toPass(),
        ]);
      }),
    );
    return orders;
  }
}

final customerOrdersProvider =
    AsyncNotifierProvider<CustomerOrdersController, CustomerOrders>(
      CustomerOrdersController.new,
    );

final pastOrdersProvider =
    AsyncNotifierProvider<CustomerOrdersController, CustomerOrders>(
      () => CustomerOrdersController(history: true),
    );

final finishedOrderProvider = FutureProvider.autoDispose
    .family<CustomerOrder?, String>((ref, id) async {
      if (ref.watch(appSessionProvider).role != AppRole.customer ||
          ref.watch(onlineProvider).asData?.value == false) {
        return null;
      }
      final rows = await ref
          .watch(ordersRepositoryProvider)
          .load('past', orderId: id);
      return rows.where((order) => order.id == id).firstOrNull;
    });
