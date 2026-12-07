import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/session/app_session.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/basket/data/basket_store.dart';
import 'package:save_it/features/basket/domain/basket.dart';

class BasketCheckout {
  const BasketCheckout({
    this.address,
    this.latitude,
    this.longitude,
    this.windowStart,
    this.windowEnd,
    required this.pricesIncludeVat,
    required this.maxActiveOrders,
    required this.activeOrders,
    required this.maxUnits,
    required this.availableByListing,
    required this.signedIn,
  });

  final String? address;
  final double? latitude;
  final double? longitude;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final bool pricesIncludeVat;
  final int maxActiveOrders;
  final int activeOrders;
  final int maxUnits;
  final Map<String, int> availableByListing;
  final bool signedIn;

  bool get atLimit => signedIn && activeOrders >= maxActiveOrders;

  int capFor(String listingId) {
    final available = availableByListing[listingId];
    if (available == null) {
      return maxUnits;
    }
    final cap = available < maxUnits ? available : maxUnits;
    return cap < 0 ? 0 : cap;
  }
}

abstract class BasketCheckoutSource {
  Future<BasketCheckout> load(Basket basket);
}

class SupabaseBasketCheckout implements BasketCheckoutSource {
  SupabaseBasketCheckout(this._ref);

  final Ref _ref;

  @override
  Future<BasketCheckout> load(Basket basket) async {
    final client = _ref.read(supabaseClientProvider);
    if (client == null || basket.restaurantId == null) {
      throw StateError('Supabase is not configured');
    }
    final settings = Map<String, dynamic>.from(
      (await client.rpc<Object?>('public_settings'))! as Map,
    );
    final detail = await client.rpc<Object?>(
      'restaurant_detail',
      params: {'restaurant_id': basket.restaurantId},
    );
    final listings = await client.rpc<Object?>(
      'restaurant_listings',
      params: {'restaurant_id': basket.restaurantId},
    );
    final detailMap = detail is Map
        ? Map<String, dynamic>.from(detail)
        : <String, dynamic>{};
    final listingRows = listings is Map
        ? (listings['listings'] as List<dynamic>? ?? const <dynamic>[])
        : const <dynamic>[];
    final available = <String, int>{};
    for (final row in listingRows) {
      if (row is Map) {
        available[row['id'] as String] = (row['available'] as num).toInt();
      }
    }
    final signedIn = _ref.read(appSessionProvider).role == AppRole.customer;
    var active = 0;
    if (signedIn) {
      final rows = await client
          .from('orders')
          .select('id')
          .eq('status', 'reserved');
      active = rows.length;
    }
    return BasketCheckout(
      address: detailMap['address'] as String?,
      latitude: (detailMap['lat'] as num?)?.toDouble(),
      longitude: (detailMap['lng'] as num?)?.toDouble(),
      windowStart: _time(detailMap['window_start']),
      windowEnd: _time(detailMap['window_end']),
      pricesIncludeVat: settings['prices_include_vat'] == true,
      maxActiveOrders: (settings['max_active_orders'] as num?)?.toInt() ?? 1,
      activeOrders: active,
      maxUnits: (settings['max_units_per_listing'] as num?)?.toInt() ?? 1,
      availableByListing: available,
      signedIn: signedIn,
    );
  }
}

DateTime? _time(Object? value) {
  if (value is! String) {
    return null;
  }
  return DateTime.tryParse(value);
}

final basketCheckoutSourceProvider = Provider<BasketCheckoutSource>(
  SupabaseBasketCheckout.new,
);

final basketCheckoutProvider = FutureProvider<BasketCheckout?>((ref) async {
  final basket = await ref.watch(basketProvider.future);
  if (basket.isEmpty) {
    return null;
  }
  return ref.watch(basketCheckoutSourceProvider).load(basket);
});
