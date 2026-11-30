import 'dart:math' as math;

import 'package:save_it/features/discovery/domain/nearby_restaurant.dart';

class RestaurantDetail {
  const RestaurantDetail({
    required this.id,
    required this.name,
    required this.isClosed,
    this.address,
    this.areaName,
    this.latitude,
    this.longitude,
    this.opensAt,
    this.closesAt,
    this.windowStart,
    this.windowEnd,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String? address;
  final String? areaName;
  final double? latitude;
  final double? longitude;
  final String? opensAt;
  final String? closesAt;
  final bool isClosed;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final String? logoUrl;

  factory RestaurantDetail.fromJson(Map<String, dynamic> json) {
    return RestaurantDetail(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      address: json['address'] as String?,
      areaName: json['area_name'] as String?,
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lng'] as num?)?.toDouble(),
      opensAt: json['opens_at'] as String?,
      closesAt: json['closes_at'] as String?,
      isClosed: json['is_closed'] == true,
      windowStart: _time(json['window_start']),
      windowEnd: _time(json['window_end']),
      logoUrl: json['logo_url'] as String?,
    );
  }
}

class RestaurantListing {
  const RestaurantListing({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.category,
    required this.tags,
    required this.originalPrice,
    required this.price,
    required this.available,
    this.photoUrl,
  });

  final String id;
  final String name;
  final int categoryId;
  final String category;
  final List<DietaryTag> tags;
  final double originalPrice;
  final double price;
  final int available;
  final String? photoUrl;

  factory RestaurantListing.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    return RestaurantListing(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? '',
      tags: [
        if (rawTags is List)
          for (final tag in rawTags)
            if (tag is Map)
              DietaryTag.fromJson(Map<String, dynamic>.from(tag)),
      ],
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0,
      price: (json['discounted_price'] as num?)?.toDouble() ?? 0,
      available: (json['available'] as num?)?.toInt() ?? 0,
      photoUrl: json['photo_url'] as String?,
    );
  }
}

class RestaurantPageData {
  const RestaurantPageData({required this.detail, required this.menu});

  final RestaurantDetail detail;
  final RestaurantMenu menu;
}

class RestaurantMenu {
  const RestaurantMenu({required this.maxUnits, required this.listings});

  final int maxUnits;
  final List<RestaurantListing> listings;

  factory RestaurantMenu.fromJson(Map<String, dynamic> json) {
    final raw = json['listings'];
    return RestaurantMenu(
      maxUnits: (json['max_units_per_listing'] as num?)?.toInt() ?? 1,
      listings: [
        if (raw is List)
          for (final row in raw)
            if (row is Map)
              RestaurantListing.fromJson(Map<String, dynamic>.from(row)),
      ],
    );
  }
}

DateTime? _time(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}

double metresBetween(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  const earth = 6371000.0;
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * earth * math.asin(math.sqrt(a));
}
