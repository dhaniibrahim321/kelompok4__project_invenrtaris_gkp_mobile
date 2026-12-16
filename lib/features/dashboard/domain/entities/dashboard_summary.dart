/// Entitas ringkasan KPI Dashboard (Pure Dart).
class DashboardSummary {
  const DashboardSummary({
    required this.totalProduk,
    required this.totalStokGudang,
    required this.totalStokDisplay,
    required this.totalStok,
    required this.jumlahMenipis,
    required this.jumlahHabis,
    required this.jumlahHampirEd,
    required this.jumlahKedaluwarsa,
  });

  final int totalProduk;
  final int totalStokGudang;
  final int totalStokDisplay;
  final int totalStok;
  final int jumlahMenipis;
  final int jumlahHabis;
  final int jumlahHampirEd;
  final int jumlahKedaluwarsa;
}
