import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/orders/data/supabase_restaurant_orders_repository.dart';
import 'package:save_it/features/business/orders/domain/restaurant_order.dart';

final restaurantOrdersProvider = FutureProvider.autoDispose
    .family<List<RestaurantOrder>, String?>((ref, status) {
      return ref.watch(restaurantOrdersRepositoryProvider).load(status);
    });
