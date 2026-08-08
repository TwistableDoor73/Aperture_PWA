import 'package:intl/intl.dart';

String formatPostDate(String? rawDate) {
  if (rawDate == null || rawDate.isEmpty) {
    return 'Unknown date';
  }

  final parsed = DateTime.tryParse(rawDate);
  if (parsed == null) {
    return rawDate;
  }

  return DateFormat('MMM d, y • HH:mm').format(parsed.toLocal());
}
