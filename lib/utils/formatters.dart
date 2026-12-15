/// Lightweight, dependency-free formatting helpers (en-AU style).
library;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// 1234.5 -> "$1,234.50"
String formatCurrency(double value) {
  final negative = value < 0;
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '${negative ? '-' : ''}\$$buffer.${parts[1]}';
}

/// "15 Dec"
String formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// "Tue, 15 Dec 2026"
String formatLongDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

/// "December 2026"
String formatMonthYear(DateTime d) => '${_monthsLong[d.month - 1]} ${d.year}';

/// "Today", "Yesterday" or "Tue, 15 Dec 2026" - used for list section headers.
String relativeDayLabel(DateTime day, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final diff = today.difference(dateOnly(day)).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return formatLongDate(day);
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
