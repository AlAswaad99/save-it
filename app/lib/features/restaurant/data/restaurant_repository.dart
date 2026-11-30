import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';

abstract class RestaurantRepository {
  Future<RestaurantPageData> load(String restaurantId);
}

class SupabaseRestaurantRepository implements RestaurantRepository {
  SupabaseRestaurantRepository(this._ref);

  final Ref _ref;

  @override
  Future<RestaurantPageData> load(String restaurantId) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    final detail = await client.rpc<Object?>(
      'restaurant_detail',
      params: {'restaurant_id': restaurantId},
    );
    final listings = await client.rpc<Object?>(
      'restaurant_listings',
      params: {'restaurant_id': restaurantId},
    );
    if (detail is! Map) {
      throw StateError('Restaurant not found');
    }
    return RestaurantPageData(
      detail: RestaurantDetail.fromJson(Map<String, dynamic>.from(detail)),
      menu: RestaurantMenu.fromJson(
        Map<String, dynamic>.from(listings! as Map),
      ),
    );
  }
}

final restaurantRepositoryProvider = Provider<RestaurantRepository>(
  SupabaseRestaurantRepository.new,
);

class RestaurantCache extends Notifier<Map<String, RestaurantPageData>> {
  @override
  Map<String, RestaurantPageData> build() => const {};

  void remember(String id, RestaurantPageData page) {
    state = {...state, id: page};
  }
}

final restaurantCacheProvider =
    NotifierProvider<RestaurantCache, Map<String, RestaurantPageData>>(
      RestaurantCache.new,
    );

final restaurantPageProvider = FutureProvider.family<RestaurantPageData, String>(
  (ref, id) async {
    final page = await ref.watch(restaurantRepositoryProvider).load(id);
    ref.read(restaurantCacheProvider.notifier).remember(id, page);
    return page;
  },
);
