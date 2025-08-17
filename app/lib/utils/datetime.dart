String formatDateTime(DateTime dt) {
  final mo = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '${dt.year}/$mo/$d $h:$m';
}

DateTime? parseDateTime(String dateStr, String timeStr) {
  try {
    final dateParts = dateStr.split('/');
    final timeParts = timeStr.split(':');
    if (dateParts.length != 3 || timeParts.length != 2) return null;
    final y = int.parse(dateParts[0]);
    final mo = int.parse(dateParts[1]);
    final d = int.parse(dateParts[2]);
    final h = int.parse(timeParts[0]);
    final m = int.parse(timeParts[1]);
    return DateTime(y, mo, d, h, m);
  } catch (_) {
    return null;
  }
}
