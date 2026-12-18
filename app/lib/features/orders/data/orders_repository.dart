import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/network/connectivity.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/orders/data/reservation_state.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';

abstract class OrdersRepository {
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  });
}

class SupabaseOrdersRepository implements OrdersRepository {
  SupabaseOrdersRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<List<CustomerOrder>>(
      client,
      'my_orders_page',
      params: {
        'scope': scope,
        'before_time': before?.reservedAt?.toUtc().toIso8601String(),
        'before_id': before?.id,
        'target_id': orderId,
      },
      decode: (json) {
        final rows = json as List<dynamic>? ?? const [];
        return [
          for (final row in rows)
            CustomerOrder.fromJson(Map<String, dynamic>.from(row as Map)),
        ];
      },
    );
  }
}

class MemoryOrdersRepository implements OrdersRepository {
  List<CustomerOrder> active = const [];
  List<CustomerOrder> past = const [];

  @override
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  }) async {
    if (scope == 'active') return active;
    if (orderId != null) return past.where((o) => o.id == orderId).toList();
    return past
        .skip(before == null ? 0 : past.indexOf(before) + 1)
        .take(25)
        .toList();
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  SupabaseOrdersRepository.new,
);

class CustomerOrdersController extends AsyncNotifier<CustomerOrders> {
  CustomerOrdersController({this.history = false});
  final bool history;
  bool more = false;
  bool fetching = false;

  Future<void> nextPage() async {
    final rows = state.value?.past;
    if (!more || fetching || rows == null || rows.isEmpty) return;
    fetching = true;
    try {
      final page = await ref
          .read(ordersRepositoryProvider)
          .load('past', before: rows.last);
      if (!ref.mounted || state.value?.past != rows) return;
      more = page.length == 25;
      state = AsyncData(
        CustomerOrders(active: const [], past: [...rows, ...page]),
      );
    } catch (error, stack) {
      if (ref.mounted && state.value?.past == rows) {
        state = AsyncError(error, stack);
      }
    } finally {
      fetching = false;
    }
  }

  @override
  Future<CustomerOrders> build() async {
    final session = ref.watch(appSessionProvider);
    if (session.role != AppRole.customer) {
      return const CustomerOrders.empty();
    }
    final online = ref.watch(onlineProvider).asData?.value ?? true;
    if (!online) {
      return const CustomerOrders.empty();
    }
    final repository = ref.watch(ordersRepositoryProvider);
    final List<CustomerOrder> active;
    if (history) {
      final page = await repository.load('past');
      more = page.length == 25;
      return CustomerOrders(active: const [], past: page);
    }
    try {
      active = await repository.load('active');
    } on StateError {
      return const CustomerOrders.empty();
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
