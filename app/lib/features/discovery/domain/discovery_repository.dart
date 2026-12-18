import 'package:save_it/features/discovery/domain/discovery_filter.dart';
import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';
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
