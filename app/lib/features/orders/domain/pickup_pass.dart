import 'package:save_it/features/basket/data/basket_checkout.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

/// Six characters from the order-code alphabet. No 0, O, 1, or I.
const orderCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// 16 random bytes, hex. This is the QR secret, not the typed code.
final pickupTokenPattern = RegExp(r'^[0-9a-f]{32}$');

String pickupQrPayload(String token) => 'saveit:v1:$token';

bool isPickupToken(String token) => pickupTokenPattern.hasMatch(token);

/// A refresh from the server has no QR secret. Keep the one saved on this phone.
PickupPass mergePickupToken(PickupPass incoming, String? cachedToken) {
  if (isPickupToken(incoming.pickupToken ?? '')) {
    return incoming;
  }
  if (!isPickupToken(cachedToken ?? '')) {
    return incoming;
  }
  return incoming.copyWithPickupToken(cachedToken);
}

String spacedOrderCode(String code) => code.trim().split('').join(' ');

bool isSafeOrderCode(String code) {
  final trimmed = code.trim();
  if (trimmed.length != 6) {
    return false;
  }
  return trimmed.split('').every(orderCodeAlphabet.contains);
}

class WindowCountdown {
  const WindowCountdown({
    required this.closed,
    required this.hours,
    required this.minutes,
  });

  final bool closed;
  final int hours;
  final int minutes;
}

/// How long until the window ends, measured from [now].
WindowCountdown windowCountdown(DateTime windowEnd, DateTime now) {
  final left = windowEnd.difference(now);
  if (left.inSeconds <= 0) {
    return const WindowCountdown(closed: true, hours: 0, minutes: 0);
  }
  return WindowCountdown(
    closed: false,
    hours: left.inHours,
    minutes: left.inMinutes.remainder(60),
  );
}

class PassItem {
  const PassItem({
    required this.name,
    required this.quantity,
    required this.lineTotal,
  });

  final String name;
  final int quantity;
  final double lineTotal;

  Map<String, Object?> toJson() => {
    'name': name,
    'quantity': quantity,
    'line_total': lineTotal,
  };

  factory PassItem.fromJson(Map<String, Object?> json) {
    return PassItem(
      name: json['name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// The pickup pass for one reserved order (C-19).
class PickupPass {
  const PickupPass({
    required this.orderId,
    required this.code,
    required this.restaurantName,
    required this.address,
    required this.windowStart,
    required this.windowEnd,
    required this.items,
    required this.total,
    required this.pricesIncludeVat,
    this.latitude,
    this.longitude,
    this.status = 'reserved',
    this.cancelReason,
    this.reservedAt,
    this.pickupToken,
  });

  final String orderId;
  final String code;
  final String? pickupToken;
  final String restaurantName;
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime windowStart;
  final DateTime windowEnd;
  final List<PassItem> items;
  final double total;
  final bool pricesIncludeVat;
  final String status;
  final String? cancelReason;
  final DateTime? reservedAt;

  bool get isReserved => status == 'reserved';

  PickupPass copyWithPickupToken(String? pickupToken) {
    return PickupPass(
      orderId: orderId,
      code: code,
      restaurantName: restaurantName,
      address: address,
      latitude: latitude,
      longitude: longitude,
      windowStart: windowStart,
      windowEnd: windowEnd,
      items: items,
      total: total,
      pricesIncludeVat: pricesIncludeVat,
      status: status,
      cancelReason: cancelReason,
      reservedAt: reservedAt,
      pickupToken: pickupToken,
    );
  }

  factory PickupPass.fromBasket({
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

  Map<String, Object?> toJson() => {
    'order_id': orderId,
    'code': code,
    'pickup_token': pickupToken,
    'restaurant_name': restaurantName,
    'address': address,
    'lat': latitude,
    'lng': longitude,
    'window_start': windowStart.toUtc().toIso8601String(),
    'window_end': windowEnd.toUtc().toIso8601String(),
    'items': items.map((item) => item.toJson()).toList(),
    'total': total,
    'prices_include_vat': pricesIncludeVat,
    'status': status,
    'cancel_reason': cancelReason,
    'reserved_at': reservedAt?.toUtc().toIso8601String(),
  };

  factory PickupPass.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'];
    final items = <PassItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          items.add(PassItem.fromJson(raw.cast<String, Object?>()));
        }
      }
    }
    return PickupPass(
      orderId: json['order_id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      pickupToken: json['pickup_token'] as String?,
      restaurantName: json['restaurant_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lng'] as num?)?.toDouble(),
      windowStart: DateTime.parse(json['window_start'] as String),
      windowEnd: DateTime.parse(json['window_end'] as String),
      items: items,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      pricesIncludeVat: json['prices_include_vat'] == true,
      status: json['status'] as String? ?? 'reserved',
      cancelReason: json['cancel_reason'] as String?,
      reservedAt: json['reserved_at'] is String
          ? DateTime.tryParse(json['reserved_at'] as String)
          : null,
    );
  }
}
