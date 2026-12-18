import 'package:save_it/features/business/pickup_window/domain/pickup_times.dart';

class PickupWindowDraft {
  const PickupWindowDraft({
    required this.date,
    required this.range,
    required this.start,
    required this.end,
  });

  final DateTime date;
  final PickupRange range;
  final ClockTime? start;
  final ClockTime? end;

  factory PickupWindowDraft.fromJson(Map<String, dynamic> json) {
    final opens = ClockTime.parse(json['opens'] as String?);
    final closes = ClockTime.parse(json['closes'] as String?);
    final overnight =
        opens != null && closes != null && closes.asMinutes < opens.asMinutes;
    return PickupWindowDraft(
      date: _calendarDate(json['date'] as String),
      range: PickupRange(
        closed: json['is_closed'] == true,
        overnight: overnight,
        opens: opens,
        closes: closes,
        earliest: ClockTime.parse(json['earliest'] as String)!,
        latest: ClockTime.parse(json['latest'] as String)!,
      ),
      start: ClockTime.parse(json['starts_at'] as String?),
      end: ClockTime.parse(json['ends_at'] as String?),
    );
  }
}

DateTime _calendarDate(String value) {
  final parts = value.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

abstract class PickupWindowRepository {
  Future<PickupWindowDraft> load();

  Future<void> save(ClockTime start, ClockTime end);
}
