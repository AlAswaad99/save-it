import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/basket/domain/basket_checkout.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

PickupPass pickupPassFromBasket({
  required Reservation reservation,
  required Basket basket,
  required BasketCheckout checkout,
}) {
  return PickupPass(
    orderId: reservation.orderId,
    code: reservation.code,
    restaurantName: basket.restaurantName ?? '',
    address: checkout.address ?? '',
    latitude: checkout.latitude,
    longitude: checkout.longitude,
    windowStart: reservation.windowStart,
    windowEnd: reservation.windowEnd,
    pickupToken: reservation.pickupToken,
    items: [
      for (final line in basket.lines)
        PassItem(
          name: line.name,
          quantity: line.qty,
          lineTotal: (double.tryParse(line.price) ?? 0) * line.qty,
        ),
    ],
    total: reservation.total,
    pricesIncludeVat: checkout.pricesIncludeVat,
  );
}
