import '../../domain/entities/dashboard_summary.dart';

class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.totalProduk,
    required super.totalStokGudang,
    required super.totalStokDisplay,
    required super.totalStok,
    required super.jumlahMenipis,
    required super.jumlahHabis,
    required super.jumlahHampirEd,
    required super.jumlahKedaluwarsa,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalProduk: ((json['total_produk'] as num?) ?? 0).toInt(),
      totalStokGudang: ((json['total_stok_gudang'] as num?) ?? 0).toInt(),
      totalStokDisplay: ((json['total_stok_display'] as num?) ?? 0).toInt(),
      totalStok: ((json['total_stok'] as num?) ?? 0).toInt(),
      jumlahMenipis: ((json['jumlah_menipis'] as num?) ?? 0).toInt(),
      jumlahHabis: ((json['jumlah_habis'] as num?) ?? 0).toInt(),
      jumlahHampirEd: ((json['jumlah_hampir_ed'] as num?) ?? 0).toInt(),
      jumlahKedaluwarsa: ((json['jumlah_kedaluwarsa'] as num?) ?? 0).toInt(),
    );
  }
}
