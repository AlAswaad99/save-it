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
