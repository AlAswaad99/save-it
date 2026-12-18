import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/listing_badge.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ListingsRepository {
  Future<List<RestaurantListing>> load();

  Future<void> remove(String listingId);
}

class SupabaseListingsRepository implements ListingsRepository {
  SupabaseListingsRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<RestaurantListing>> load() async {
    final client = _client();
    final raw = await callRpc<dynamic>(client, 'my_listings');
    final rows = raw is List ? raw : const <dynamic>[];
    return [
      for (final row in rows)
        RestaurantListing.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  @override
  Future<void> remove(String listingId) async {
    await callRpc<dynamic>(
      _client(),
      'remove_listing',
      params: {'listing_id': listingId},
    );
  }

  SupabaseClient _client() {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }
}

final listingsRepositoryProvider = Provider<ListingsRepository>(
  SupabaseListingsRepository.new,
);

final restaurantListingsProvider =
    FutureProvider.autoDispose<List<RestaurantListing>>(
      (ref) => ref.watch(listingsRepositoryProvider).load(),
    );
