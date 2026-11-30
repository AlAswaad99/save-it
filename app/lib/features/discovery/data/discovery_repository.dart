import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/location/data/origin_store.dart';
import 'package:save_it/features/location/domain/search_origin.dart';

class DiscoveryPage {
  const DiscoveryPage({
    required this.restaurants,
    required this.radiusM,
    required this.categories,
    required this.tags,
  });

  final List<NearbyRestaurant> restaurants;
  final int radiusM;
  final List<MenuCategory> categories;
  final List<DietaryTag> tags;
}

abstract class DiscoveryRepository {
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  });
}

class SupabaseDiscoveryRepository implements DiscoveryRepository {
  SupabaseDiscoveryRepository(this._ref);

  final Ref _ref;

  @override
  Future<DiscoveryPage> load({
    required SearchOrigin origin,
    required DiscoveryFilter filter,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    final settings = await client.rpc<Object?>('public_settings');
    final settingsMap = Map<String, dynamic>.from(settings! as Map);
    final radius = (settingsMap['search_radius_m'] as num?)?.toInt() ?? 0;
    final categoryRows = await client
        .from('categories')
        .select('id, name')
        .order('sort');
    final tagRows = await client
        .from('dietary_tags')
        .select('id, name')
        .order('sort');
    final query = filter.query.trim();
    final rows = await client.rpc<List<dynamic>>(
      'nearby_restaurants',
      params: {
        'lat': origin.latitude,
        'lng': origin.longitude,
        'category_id': filter.categoryId,
        'tag_ids': filter.tagIds.isEmpty ? null : filter.tagIds,
        'q': query.isEmpty ? null : query,
      },
    );
    return DiscoveryPage(
      radiusM: radius,
      categories: [
        for (final row in categoryRows)
          MenuCategory.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
      tags: [
        for (final row in tagRows)
          DietaryTag.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
      restaurants: [
        for (final row in rows)
          NearbyRestaurant.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
    );
  }
}

final discoveryRepositoryProvider = Provider<DiscoveryRepository>(
  SupabaseDiscoveryRepository.new,
);

class DiscoveryFilterController extends Notifier<DiscoveryFilter> {
  @override
  DiscoveryFilter build() => const DiscoveryFilter();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void apply(DiscoveryFilter filter) {
    state = filter;
  }

  void clear() {
    state = const DiscoveryFilter();
  }

  void toggleCategory(int id) {
    state = state.categoryId == id
        ? state.copyWith(clearCategory: true)
        : state.copyWith(categoryId: id);
  }
}

final discoveryFilterProvider =
    NotifierProvider<DiscoveryFilterController, DiscoveryFilter>(
      DiscoveryFilterController.new,
    );

class DiscoveryCache extends Notifier<DiscoveryPage?> {
  @override
  DiscoveryPage? build() => null;

  void remember(DiscoveryPage page) => state = page;
}

final discoveryCacheProvider =
    NotifierProvider<DiscoveryCache, DiscoveryPage?>(DiscoveryCache.new);

final discoveryProvider = FutureProvider<DiscoveryPage?>((ref) async {
  final origin = await ref.watch(searchOriginProvider.future);
  if (origin == null) {
    return null;
  }
  final filter = ref.watch(discoveryFilterProvider);
  final page = await ref
      .watch(discoveryRepositoryProvider)
      .load(origin: origin, filter: filter);
  ref.read(discoveryCacheProvider.notifier).remember(page);
  return page;
});
