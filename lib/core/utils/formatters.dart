/// Small formatting helpers shared across screens.
class Fmt {
  Fmt._();

  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 11) return 'Good morning';
    if (h < 15) return 'Good afternoon';
    if (h < 19) return 'Good evening';
    return 'Good night';
  }

  static String kg(double? v) => v == null ? '—' : '${_trim(v)} kg';
  static String signedKg(double v) =>
      '${v > 0 ? '+' : ''}${_trim(v)} kg';

  static String _trim(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  static String minutesToClock(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String liters(int glasses) {
    final l = glasses * 250 / 1000;
    return '${l.toStringAsFixed(l % 1 == 0 ? 0 : 1)} L';
  }
}
