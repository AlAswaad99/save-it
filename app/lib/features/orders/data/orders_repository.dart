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
  Future<List<CustomerOrder>> load(String scope);
}

class SupabaseOrdersRepository implements OrdersRepository {
  SupabaseOrdersRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<CustomerOrder>> load(String scope) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<List<CustomerOrder>>(
      client,
      'my_orders',
      params: {'scope': scope},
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
  Future<List<CustomerOrder>> load(String scope) async {
    return scope == 'active' ? active : past;
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  SupabaseOrdersRepository.new,
);

class CustomerOrdersController extends AsyncNotifier<CustomerOrders> {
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
    final List<CustomerOrder> past;
    try {
      active = await repository.load('active');
      past = await repository.load('past');
    } on StateError {
      return const CustomerOrders.empty();
    }
    final orders = CustomerOrders(active: active, past: past);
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
