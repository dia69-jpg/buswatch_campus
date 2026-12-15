import 'package:material_ui/material_ui.dart';

/// Converts "#1E88E5" (or "1E88E5") to a Color. Falls back to blue.
Color colorFromHex(String hex) {
  var value = hex.replaceAll('#', '').trim();
  if (value.length == 6) value = 'FF$value';
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) return const Color(0xFF1E88E5);
  return Color(parsed);
}

/// Formats a DateTime as HH:mm (e.g. 08:05).
String formatHm(DateTime time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// Human readable age of a report: "À l'instant", "Il y a 5 min"...
String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inSeconds < 60) return "À l'instant";
  if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
  return 'Il y a ${diff.inDays} j';
}