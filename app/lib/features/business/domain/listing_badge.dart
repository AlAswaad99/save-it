import 'package:save_it/core/widgets/save_it_badge.dart';

SaveItBadgeKind badgeKind(String badge) {
  return switch (badge) {
    'draft' => SaveItBadgeKind.draft,
    'sold_out' => SaveItBadgeKind.soldOut,
    'hidden' => SaveItBadgeKind.hidden,
    _ => SaveItBadgeKind.live,
  };
}

class RestaurantListing {
  const RestaurantListing({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.originalFils,
    required this.discountedFils,
    required this.quantity,
    required this.reserved,
    required this.photoPath,
    required this.badge,
  });

  final String id;
  final String name;
  final int categoryId;
  final int originalFils;
  final int discountedFils;
  final int quantity;
  final int reserved;
  final String? photoPath;
  final String badge;

  int get left => quantity - reserved;

  factory RestaurantListing.fromJson(Map<String, dynamic> json) {
    return RestaurantListing(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: (json['category_id'] as num).toInt(),
      originalFils: _fils(json['original_price']),
      discountedFils: _fils(json['discounted_price']),
      quantity: (json['quantity'] as num).toInt(),
      reserved: (json['quantity_reserved'] as num).toInt(),
      photoPath: json['photo_path'] as String?,
      badge: json['badge'] as String? ?? 'live',
    );
  }
}

int _fils(Object? value) {
  final amount = value is num ? value.toDouble() : double.parse('$value');
  return (amount * 100).round();
}
