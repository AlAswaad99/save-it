import 'package:save_it/features/orders/domain/pickup_pass.dart';

/// One of today's orders from `restaurant_orders` (BM-08).
class RestaurantOrder {
  const RestaurantOrder({
    required this.id,
    required this.code,
    required this.status,
    required this.customerName,
    required this.reservedAt,
    required this.windowStart,
    required this.windowEnd,
    required this.total,
    required this.items,
    this.cancelReason,
    this.cancelNote,
  });

  final String id;
  final String code;
  final String status;
  final String customerName;
  final DateTime reservedAt;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double total;
  final String? cancelReason;
  final String? cancelNote;
  final List<PassItem> items;

  bool get isReserved => status == 'reserved';

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory RestaurantOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <PassItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          items.add(PassItem.fromJson(raw.cast<String, Object?>()));
        }
      }
    }
    return RestaurantOrder(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      status: json['status'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      reservedAt: DateTime.parse(json['reserved_at'] as String),
      windowStart: DateTime.parse(json['window_start'] as String),
      windowEnd: DateTime.parse(json['window_end'] as String),
      total: _money(json['total']),
      cancelReason: json['cancel_reason'] as String?,
      cancelNote: json['cancel_note'] as String?,
      items: items,
    );
  }
}

double _money(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}
