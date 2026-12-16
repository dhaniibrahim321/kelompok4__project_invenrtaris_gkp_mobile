import 'aktivitas_item.dart';
import 'dashboard_summary.dart';
import 'peringatan_ed.dart';
import 'peringatan_stok.dart';

/// Agregasi seluruh data yang dibutuhkan halaman Dashboard (Pure Dart).
class DashboardData {
  const DashboardData({
    required this.summary,
    required this.peringatanStok,
    required this.peringatanEd,
    required this.aktivitasTerbaru,
  });

  final DashboardSummary summary;
  final List<PeringatanStok> peringatanStok;
  final List<PeringatanEd> peringatanEd;
  final List<AktivitasItem> aktivitasTerbaru;
}
