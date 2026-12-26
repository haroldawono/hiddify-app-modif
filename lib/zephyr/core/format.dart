import 'package:intl/intl.dart';

/// Formate une quantité d'octets en français.
/// Moins de 1 Go : en Mo sans décimale (« 640 Mo »).
/// À partir de 1 Go : une décimale avec virgule (« 2,3 Go »).
String formatBytes(int bytes) {
  const go = 1024 * 1024 * 1024;
  const mo = 1024 * 1024;
  if (bytes < go) {
    return '${(bytes / mo).round()} Mo';
  }
  return '${(bytes / go).toStringAsFixed(1).replaceAll('.', ',')} Go';
}

/// Formate le temps restant avant expiration.
/// 24 h ou plus : « 29 j 22 h ».
/// Moins de 24 h : « HH:MM:SS » (mis à jour chaque seconde par l'appelant).
/// Expiré : « Expiré ».
/// Sans date : « Illimité ».
String formatRemaining(DateTime? expiresAt) {
  if (expiresAt == null) return 'Illimité';
  final now = DateTime.now();
  if (expiresAt.isBefore(now)) return 'Expiré';
  final diff = expiresAt.difference(now);
  if (diff.inHours >= 24) {
    return '${diff.inDays} j ${diff.inHours.remainder(24)} h';
  }
  return '${diff.inHours.toString().padLeft(2, '0')}:${diff.inMinutes.remainder(60).toString().padLeft(2, '0')}:${diff.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}

/// Formate la date d'expiration en français (intl, locale fr).
/// « Expire le 19 janv. 2027 ».
String formatExpiry(DateTime? expiresAt) {
  if (expiresAt == null) return 'Illimité';
  final f = DateFormat('dd MMM yyyy', 'fr');
  return 'Expire le ${f.format(expiresAt)}';
}
