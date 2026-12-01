class NearbyRestaurant {
  const NearbyRestaurant({
    required this.id,
    required this.name,
    required this.distanceM,
    required this.windowStart,
    required this.windowEnd,
    required this.minPrice,
    required this.itemsLeft,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String? logoUrl;
  final double distanceM;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double minPrice;
  final int itemsLeft;

  factory NearbyRestaurant.fromJson(Map<String, dynamic> json) {
    return NearbyRestaurant(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      logoUrl: json['logo_url'] as String?,
      distanceM: (json['distance_m'] as num?)?.toDouble() ?? 0,
      windowStart: DateTime.parse(json['window_start'] as String),
      windowEnd: DateTime.parse(json['window_end'] as String),
      minPrice: (json['min_price'] as num?)?.toDouble() ?? 0,
      itemsLeft: (json['items_left'] as num?)?.toInt() ?? 0,
    );
  }
}

class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}

class DietaryTag {
  const DietaryTag({required this.id, required this.name});

  final int id;
  final String name;

  /// The stored name is "Contains nuts". The chip reads "No nuts".
  bool get hidesNuts => name == 'Contains nuts';

  factory DietaryTag.fromJson(Map<String, dynamic> json) {
    return DietaryTag(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}

/// Up to two initials for a restaurant that has no logo.
String restaurantInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2);
  return parts.map((part) => part[0].toUpperCase()).join();
}
