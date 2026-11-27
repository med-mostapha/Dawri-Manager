import 'package:intl/intl.dart';

String getNow() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
}

/// A stored date ("2026-03-15 14:30", see [getNow]) as a short date in the
/// user's language, e.g. "Mar 15, 2026" or "15 مارس 2026".
/// Anything that can't be parsed is shown as it is.
String formatStoredDate(String stored, String locale) {
  final date = DateTime.tryParse(stored);
  if (date == null) return stored;

  try {
    return DateFormat.yMMMd(locale).format(date);
  } catch (_) {
    // Date symbols for this locale not loaded.
    return stored;
  }
}
