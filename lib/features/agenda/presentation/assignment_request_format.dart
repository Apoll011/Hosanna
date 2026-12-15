import 'package:intl/intl.dart';

String formatAssignmentDate(String raw, String locale) {
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;
  return DateFormat.yMMMEd(locale).format(date.toLocal());
}

String formatAssignmentTime(String raw, String locale) {
  final parts = raw.split(':');
  if (parts.length < 2) return raw;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return raw;
  final time = DateTime(2000, 1, 1, hour, minute);
  return DateFormat.Hm(locale).format(time);
}
