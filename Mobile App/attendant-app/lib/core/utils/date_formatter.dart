class DateFormatter {
  DateFormatter._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];

  /// e.g. "Jul 15, 10:32 AM"
  static String format(DateTime? dt) {
    if (dt == null) return '-';
    final month = _months[dt.month - 1];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour < 12 ? 'AM' : 'PM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$month ${dt.day}, $hour12:$minute $period';
  }

  /// e.g. "2h 15m" between entry and exit, or "-" if either is missing.
  static String duration(DateTime? start, DateTime? end) {
    if (start == null || end == null) return '-';
    final diff = end.difference(start);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
  }
}
