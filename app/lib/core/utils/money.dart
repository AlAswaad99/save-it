/// Displays an AED amount copied onto an order or listing.
///
/// The "incl. VAT" suffix is added later, when `prices_include_vat` is read
/// from `app_settings`.
String formatAed(num amount) {
  return 'AED ${amount.toStringAsFixed(2)}';
}

/// A price on a card or basket total. Whole amounts drop the cents.
String formatAedCompact(num amount) {
  final whole = amount == amount.roundToDouble();
  final text = whole
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return 'AED $text';
}

/// Metres from `nearby_restaurants`, shown as `1.2 km` or `800 m`.
String formatDistance(double metres) {
  if (metres < 1000) {
    return '${metres.round()} m';
  }
  return '${(metres / 1000).toStringAsFixed(1)} km';
}

/// `search_radius_m` for the "within 10 km" line.
String formatRadius(int metres) {
  final km = metres / 1000;
  final text = km == km.roundToDouble()
      ? km.toStringAsFixed(0)
      : km.toStringAsFixed(1);
  return '$text km';
}
