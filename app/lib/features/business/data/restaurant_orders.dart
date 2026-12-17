import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/restaurant_order.dart';

abstract class RestaurantOrdersRepository {
  Future<List<RestaurantOrder>> load(String? status);
}

class SupabaseRestaurantOrdersRepository implements RestaurantOrdersRepository {
  SupabaseRestaurantOrdersRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<RestaurantOrder>> load(String? status) {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return callRpc<List<RestaurantOrder>>(
      client,
      'restaurant_orders',
      params: status == null ? null : {'status': status},
      decode: (json) {
        final rows = json as List<dynamic>? ?? const [];
        return [
          for (final row in rows)
            RestaurantOrder.fromJson(Map<String, dynamic>.from(row as Map)),
        ];
      },
    );
  }
}

final restaurantOrdersRepositoryProvider = Provider<RestaurantOrdersRepository>(
  SupabaseRestaurantOrdersRepository.new,
);

/// Null loads every status. A status value is the filter.
final restaurantOrdersProvider = FutureProvider.autoDispose
    .family<List<RestaurantOrder>, String?>((ref, status) {
      return ref.watch(restaurantOrdersRepositoryProvider).load(status);
    });
