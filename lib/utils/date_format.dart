import 'package:intl/intl.dart';

String fmtDate(DateTime d) => DateFormat('dd MMM, yyyy').format(d);

bool isOverdue(DateTime d) {
  // Consider overdue if strictly before today (ignore time-of-day edge cases if you prefer)
  final now = DateTime.now();
  return d.isBefore(DateTime(now.year, now.month, now.day));
}

bool isDueSoon(DateTime d) {
  final now = DateTime.now();
  return d.isAfter(now) && d.isBefore(now.add(const Duration(days: 2)));
}
