import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/listings/data/supabase_listings_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_badge.dart';

final restaurantListingsProvider =
    FutureProvider.autoDispose<List<RestaurantListing>>(
      (ref) => ref.watch(listingsRepositoryProvider).load(),
    );
