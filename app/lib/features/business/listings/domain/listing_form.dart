/// Prices in fils (1/100 AED) so the minimum discount check does not use binary floats.
class ListingPrices {
  const ListingPrices({
    required this.originalFils,
    required this.discountedFils,
    required this.quantity,
    required this.reserved,
    required this.minDiscount,
  });

  final int? originalFils;
  final int? discountedFils;
  final int quantity;
  final int reserved;
  final double minDiscount;

  bool get hasPrices =>
      originalFils != null &&
      discountedFils != null &&
      originalFils! > 0 &&
      discountedFils! >= 0;

  /// Whole percent off, rounded to the nearest percent. 15 off 40 is 63.
  int? get percentOff {
    if (!hasPrices) {
      return null;
    }
    final drop = originalFils! - discountedFils!;
    return ((drop * 100) + (originalFils! ~/ 2)) ~/ originalFils!;
  }

  int? get maxDiscountedFils {
    if (originalFils == null || originalFils! <= 0) {
      return null;
    }
    final keep = (10000 - (minDiscount * 10000).round()).clamp(0, 10000);
    return (originalFils! * keep) ~/ 10000;
  }

  bool get discountTooSmall {
    final max = maxDiscountedFils;
    if (!hasPrices || max == null) {
      return false;
    }
    return discountedFils! > max;
  }

  bool get quantityTooLow => quantity < reserved || quantity < 1;

  bool get canSave =>
      hasPrices && !discountTooSmall && !quantityTooLow && quantity > 0;
}

int? parseAedFils(String text) {
  final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
  if (cleaned.isEmpty || cleaned == '.') {
    return null;
  }
  final parts = cleaned.split('.');
  if (parts.length > 2) {
    return null;
  }
  final dirhams = int.tryParse(parts[0].isEmpty ? '0' : parts[0]);
  if (dirhams == null) {
    return null;
  }
  final fraction = parts.length == 1 ? '00' : ('${parts[1]}00').substring(0, 2);
  final fils = int.tryParse(fraction);
  if (fils == null) {
    return null;
  }
  return dirhams * 100 + fils;
}

String formatFils(int fils) {
  final dirhams = fils ~/ 100;
  final fraction = (fils % 100).toString().padLeft(2, '0');
  return 'AED $dirhams.$fraction';
}
