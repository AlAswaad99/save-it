import 'package:freezed_annotation/freezed_annotation.dart';

part 'basket_checkout.freezed.dart';

@Freezed(toStringOverride: false, fromJson: false, toJson: false)
abstract class BasketCheckout with _$BasketCheckout {
  const BasketCheckout._();
  const factory BasketCheckout({
    String? address,
    double? latitude,
    double? longitude,
    DateTime? windowStart,
    DateTime? windowEnd,
    required bool pricesIncludeVat,
    required int maxActiveOrders,
    required int activeOrders,
    required int maxUnits,
    required Map<String, int> availableByListing,
    required bool signedIn,
  }) = _BasketCheckout;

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
