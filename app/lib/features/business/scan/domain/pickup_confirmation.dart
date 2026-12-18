import 'dart:convert';

import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/features/orders/domain/pickup_pass.dart';

/// A collected order from `confirm_pickup`.
class PickupCollected {
  const PickupCollected({
    required this.orderId,
    required this.customerName,
    required this.items,
    required this.total,
  });

  final String orderId;
  final String customerName;
  final List<PassItem> items;
  final double total;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory PickupCollected.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <PassItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          items.add(PassItem.fromJson(raw.cast<String, Object?>()));
        }
      }
    }
    return PickupCollected(
      orderId: json['order_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      items: items,
      total: _money(json['total']),
    );
  }
}

/// Turns a `confirm_pickup` payload into a collection, or an [AppException]
/// when the function returned `{error}` instead of raising.
PickupCollected decodePickup(dynamic json) {
  final map = Map<String, dynamic>.from(json as Map);
  final error = map['error'];
  if (error is String && error.isNotEmpty) {
    final detail = map['detail'];
    throw AppException(
      error,
      detail: detail == null ? null : jsonEncode(detail),
    );
  }
  return PickupCollected.fromJson(map);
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
