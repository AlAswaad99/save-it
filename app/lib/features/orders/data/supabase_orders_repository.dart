import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/orders/domain/customer_order.dart';
import 'package:save_it/features/orders/domain/orders_repository.dart';

// Matches the my_orders_page RPC limit.
const historyPageSize = 25;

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

final ordersRepositoryProvider = Provider<OrdersRepository>(
  SupabaseOrdersRepository.new,
);
