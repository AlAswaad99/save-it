import 'dart:async';

import 'package:save_it/features/orders/data/supabase_orders_repository.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';
import 'package:save_it/features/orders/domain/orders_repository.dart';

class MemoryOrdersRepository implements OrdersRepository {
  bool failNextPage = false;
  List<CustomerOrder> active = const [];
  List<CustomerOrder> past = const [];

  @override
  Future<List<CustomerOrder>> load(
    String scope, {
    CustomerOrder? before,
    String? orderId,
  }) async {
    if (before != null && failNextPage) {
      failNextPage = false;
      throw StateError('Page unavailable');
    }
    if (scope == 'active') return active;
    if (orderId != null) return past.where((o) => o.id == orderId).toList();
    return past
        .skip(before == null ? 0 : past.indexOf(before) + 1)
        .take(historyPageSize)
        .toList();
  }
}
