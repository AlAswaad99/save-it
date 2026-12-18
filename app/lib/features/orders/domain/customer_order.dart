import 'package:save_it/features/orders/domain/pickup_pass.dart';

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.code,
    required this.status,
    required this.restaurantName,
    required this.address,
    required this.windowStart,
    required this.windowEnd,
    required this.total,
    required this.items,
    this.latitude,
    this.longitude,
    this.cancelReason,
    this.cancelNote,
    this.reservedAt,
    this.serverTime,
  });

  final String id;
  final String code;
  final String status;
  final String restaurantName;
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double total;
  final String? cancelReason;
  final String? cancelNote;
  final DateTime? reservedAt;
  final DateTime Function()? serverTime;
  final List<PassItem> items;

  bool get isReserved => status == 'reserved';

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  PickupPass toPass() {
    return PickupPass(
      orderId: id,
      code: code,
      restaurantName: restaurantName,
      address: address,
      latitude: latitude,
      longitude: longitude,
      windowStart: windowStart,
      windowEnd: windowEnd,
      items: items,
      total: total,
      pricesIncludeVat: true,
      status: status,
      cancelReason: cancelReason,
      reservedAt: reservedAt,
    );
  }

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <PassItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          items.add(PassItem.fromJson(raw.cast<String, Object?>()));
        }
      }
    }
    final server = DateTime.tryParse(json['server_now'] as String? ?? '');
    final elapsed = Stopwatch()..start();
    return CustomerOrder(
      serverTime: server == null ? null : () => server.add(elapsed.elapsed),
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      status: json['status'] as String? ?? '',
      restaurantName: json['restaurant_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lng'] as num?)?.toDouble(),
      windowStart: DateTime.parse(json['window_start'] as String),
      windowEnd: DateTime.parse(json['window_end'] as String),
      total: (json['total'] as num?)?.toDouble() ?? 0,
      cancelReason: json['cancel_reason'] as String?,
      cancelNote: json['cancel_note'] as String?,
      reservedAt: json['reserved_at'] is String
          ? DateTime.tryParse(json['reserved_at'] as String)
          : null,
      items: items,
    );
  }
}

class CustomerOrders {
  const CustomerOrders({required this.active, required this.past});

  const CustomerOrders.empty() : active = const [], past = const [];

  final List<CustomerOrder> active;
  final List<CustomerOrder> past;

  CustomerOrder? find(String id) {
    for (final order in active) {
      if (order.id == id) {
        return order;
      }
    }
    for (final order in past) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }
}
