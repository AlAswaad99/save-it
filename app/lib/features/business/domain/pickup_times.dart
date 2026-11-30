/// A clock time on the restaurant's business day. Minutes are 0 or 30.
class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute);

  final int hour;
  final int minute;

  int get asMinutes => hour * 60 + minute;

  String get label {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static ClockTime? parse(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    final parts = value.split(':');
    if (parts.length < 2) {
      return null;
    }
    return ClockTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  @override
  int compareTo(ClockTime other) => asMinutes.compareTo(other.asMinutes);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.asMinutes == asMinutes;

  @override
  int get hashCode => asMinutes;
}

/// The overlap of today's opening hours and the pickup bounds.
class PickupRange {
  const PickupRange({
    required this.closed,
    required this.overnight,
    required this.opens,
    required this.closes,
    required this.earliest,
    required this.latest,
  });

  final bool closed;
  final bool overnight;
  final ClockTime? opens;
  final ClockTime? closes;
  final ClockTime earliest;
  final ClockTime latest;

  ClockTime? get first {
    if (closed || opens == null) {
      return null;
    }
    return opens!.asMinutes > earliest.asMinutes ? opens : earliest;
  }

  ClockTime? get last {
    if (closed || opens == null) {
      return null;
    }
    if (overnight || closes == null) {
      return latest;
    }
    return closes!.asMinutes < latest.asMinutes ? closes : latest;
  }

  List<ClockTime> starts() => _steps(first, last, includeEnd: false);

  List<ClockTime> endsAfter(ClockTime start) {
    final next = ClockTime(0, 0)._plus(start.asMinutes + 30);
    return _steps(next, last, includeEnd: true);
  }
}

List<ClockTime> _steps(
  ClockTime? from,
  ClockTime? until, {
  required bool includeEnd,
}) {
  if (from == null || until == null) {
    return const [];
  }
  final start = _ceilHalfHour(from.asMinutes);
  final end = _floorHalfHour(until.asMinutes);
  final last = includeEnd ? end : end - 30;
  if (start > last || last >= 24 * 60) {
    return const [];
  }
  final times = <ClockTime>[];
  for (var minute = start; minute <= last; minute += 30) {
    times.add(ClockTime(minute ~/ 60, minute % 60));
  }
  return times;
}

int _ceilHalfHour(int minutes) {
  final remainder = minutes % 30;
  if (remainder == 0) {
    return minutes;
  }
  return minutes + (30 - remainder);
}

int _floorHalfHour(int minutes) => minutes - (minutes % 30);

extension on ClockTime {
  ClockTime _plus(int minutes) => ClockTime(minutes ~/ 60, minutes % 60);
}
