import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/discovery_repository.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
import 'package:save_it/features/location/domain/search_origin.dart';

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
