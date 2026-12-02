import 'package:intl/intl.dart';

/// Display formatting helpers.
abstract class AppFormatters {
  AppFormatters._();

  static String number(int n) => NumberFormat.decimalPattern().format(n);

  static String compact(int n) => NumberFormat.compact().format(n);

  static String date(DateTime d) =>
      DateFormat('d MMM yyyy').format(d);

  static String dateShort(DateTime d) => DateFormat('d MMM').format(d);

  static String time(DateTime d) => DateFormat.jm().format(d);

  static String dateTime(DateTime d) =>
      DateFormat('d MMM yyyy · HH:mm').format(d);

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return dateShort(d);
  }

  static String countdown(Duration d) {
    if (d.isNegative) return 'started';
    final days = d.inDays;
    final hours = d.inHours.remainder(24);
    final mins = d.inMinutes.remainder(60);
    if (days > 0) return '${days}d ${hours}h left';
    if (hours > 0) return '${hours}h ${mins}m left';
    return '${mins}m left';
  }

  /// initials for avatars without a photo.
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
