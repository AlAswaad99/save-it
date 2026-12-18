import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';

part 'customer_order.freezed.dart';

@Freezed(toStringOverride: false, fromJson: false, toJson: false)
abstract class CustomerOrder with _$CustomerOrder {
  const CustomerOrder._();
  const factory CustomerOrder({
    required String id,
    required String code,
    required String status,
    required String restaurantName,
    required String address,
    required DateTime windowStart,
    required DateTime windowEnd,
    required double total,
    required List<PassItem> items,
    double? latitude,
    double? longitude,
    String? cancelReason,
    String? cancelNote,
    DateTime? reservedAt,
    DateTime Function()? serverTime,
  }) = _CustomerOrder;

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

@freezed
abstract class CustomerOrders with _$CustomerOrders {
  const CustomerOrders._();
  const factory CustomerOrders({
    @Default([]) List<CustomerOrder> active,
    @Default([]) List<CustomerOrder> past,
    @Default(false) bool hasMore,
    @Default(false) bool loadingMore,
    @Default(false) bool pageFailed,
  }) = _CustomerOrders;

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
