/// Gulf Standard Time is UTC+4 and does not observe daylight saving.
const Duration dubaiOffset = Duration(hours: 4);

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// A short Asia/Dubai date such as "Mon 27 Oct".
String formatDubaiDay(DateTime instant) {
  final dubai = instant.toUtc().add(dubaiOffset);
  return '${_shortWeekdays[dubai.weekday - 1]} ${dubai.day} ${_shortMonths[dubai.month - 1]}';
}

bool sameDubaiDay(DateTime a, DateTime b) {
  final left = a.toUtc().add(dubaiOffset);
  final right = b.toUtc().add(dubaiOffset);
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

/// A calendar date such as "Thursday 29 October", from the date itself.
String formatDubaiDate(DateTime date) {
  final calendar = DateTime.utc(date.year, date.month, date.day);
  return '${_weekdays[calendar.weekday - 1]} ${calendar.day} ${_months[calendar.month - 1]}';
}

/// 24-hour clock in Asia/Dubai, independent of the device time zone.
String formatDubaiTime(DateTime instant) {
  final dubai = instant.toUtc().add(dubaiOffset);
  final hour = dubai.hour.toString().padLeft(2, '0');
  final minute = dubai.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
