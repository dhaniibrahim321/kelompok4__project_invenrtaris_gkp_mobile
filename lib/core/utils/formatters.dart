import 'package:intl/intl.dart';

/// Helper pemformatan tanggal Indonesia, angka ribuan, dan perhitungan ED.
final class AppFormatters {
  AppFormatters._();

  static final DateFormat _shortDate = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _longDate = DateFormat('dd MMMM yyyy', 'id_ID');
  static final DateFormat _timeOnly = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final NumberFormat _number = NumberFormat('#,##0', 'id_ID');

  /// Contoh: `17 Des 2026`
  static String formatTanggal(DateTime date) => _shortDate.format(date);

  /// Contoh: `17 Desember 2026`
  static String formatTanggalLengkap(DateTime date) => _longDate.format(date);

  /// Contoh: `14:30`
  static String formatWaktu(DateTime date) => _timeOnly.format(date.toLocal());

  /// Contoh: `2026-12-17` (format standar parameter DATE PostgreSQL/Supabase)
  static String formatIsoDate(DateTime date) => _isoDate.format(date);

  /// Contoh: `1.250`
  static String formatAngka(num value) => _number.format(value);

  /// Menghitung sisa hari menuju [tanggalKedaluwarsa] relatif terhadap hari ini.
  /// Nilai `<= 0` berarti sudah kedaluwarsa.
  static int sisaHari(DateTime tanggalKedaluwarsa) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
      tanggalKedaluwarsa.year,
      tanggalKedaluwarsa.month,
      tanggalKedaluwarsa.day,
    );
    return exp.difference(today).inDays;
  }
}
