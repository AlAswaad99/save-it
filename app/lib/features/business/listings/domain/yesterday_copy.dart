class YesterdayCopy {
  const YesterdayCopy({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.originalFils,
    required this.discountedFils,
    required this.quantity,
  });

  final String id;
  final String name;
  final int categoryId;
  final int originalFils;
  final int discountedFils;
  final int quantity;

  factory YesterdayCopy.fromJson(Map<String, dynamic> json) {
    return YesterdayCopy(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: (json['category_id'] as num).toInt(),
      originalFils: _fils(json['original_price']),
      discountedFils: _fils(json['discounted_price']),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

int _fils(Object? value) {
  final amount = value is num ? value.toDouble() : double.parse('$value');
  return (amount * 100).round();
}
