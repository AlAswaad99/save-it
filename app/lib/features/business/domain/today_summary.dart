/// Counts from `today_summary` for the restaurant's Asia/Dubai day.
class TodaySummary {
  const TodaySummary({
    required this.status,
    required this.supportEmail,
    required this.date,
    required this.windowStart,
    required this.windowEnd,
    required this.liveListings,
    required this.itemsLeft,
    required this.reserved,
    required this.collected,
    this.cancellationWarning = false,
  });

  final String status;
  final String supportEmail;
  final DateTime date;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final int liveListings;
  final int itemsLeft;
  final int reserved;
  final int collected;
  final bool cancellationWarning;

  bool get windowSet => windowStart != null && windowEnd != null;

  bool get suspended => status == 'suspended';

  factory TodaySummary.fromJson(Map<String, dynamic> json) {
    final window = json['window'];
    Map<String, dynamic>? windowMap;
    if (window is Map<String, dynamic>) {
      windowMap = window;
    } else if (window is Map) {
      windowMap = Map<String, dynamic>.from(window);
    }
    return TodaySummary(
      status: json['status'] as String? ?? 'active',
      supportEmail: json['support_email'] as String? ?? '',
      date: _date(json['date'] as String),
      windowStart: _instant(windowMap?['starts_at']),
      windowEnd: _instant(windowMap?['ends_at']),
      liveListings: _count(json['live_listings']),
      itemsLeft: _count(json['items_left']),
      reserved: _count(json['reserved']),
      collected: _count(json['collected']),
      cancellationWarning: json['cancellation_warning'] == true,
    );
  }
}

class BusinessHome {
  const BusinessHome({required this.restaurantName, required this.summary});

  final String restaurantName;
  final TodaySummary summary;
}

DateTime _date(String value) {
  final parts = value.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

DateTime? _instant(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  return DateTime.parse(value);
}

int _count(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return 0;
}
