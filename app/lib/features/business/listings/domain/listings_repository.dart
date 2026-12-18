import 'package:save_it/features/business/listings/domain/listing_badge.dart';

abstract class ListingsRepository {
  Future<List<RestaurantListing>> load();

  Future<void> remove(String listingId);
}
