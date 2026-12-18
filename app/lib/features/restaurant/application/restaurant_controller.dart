import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/restaurant/data/supabase_restaurant_repository.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';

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

final restaurantPageProvider =
    FutureProvider.family<RestaurantPageData, String>((ref, id) async {
      final page = await ref.watch(restaurantRepositoryProvider).load(id);
      ref.read(restaurantCacheProvider.notifier).remember(id, page);
      return page;
    });
