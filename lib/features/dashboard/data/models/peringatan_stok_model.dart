import '../../domain/entities/peringatan_stok.dart';

class PeringatanStokModel extends PeringatanStok {
  const PeringatanStokModel({
    required super.idBarang,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.satuan,
    required super.stokMinimum,
    required super.totalGudang,
    required super.totalDisplay,
    required super.totalStok,
    required super.statusStok,
  });

  factory PeringatanStokModel.fromJson(Map<String, dynamic> json) {
    return PeringatanStokModel(
      idBarang: (json['id_barang'] as num).toInt(),
      sku: (json['sku'] as String?) ?? '',
      namaBarang: (json['nama_barang'] as String?) ?? '',
      brand: (json['brand'] as String?) ?? '',
      satuan: (json['satuan'] as String?) ?? 'pcs',
      stokMinimum: ((json['stok_minimum'] as num?) ?? 0).toInt(),
      totalGudang: ((json['total_gudang'] as num?) ?? 0).toInt(),
      totalDisplay: ((json['total_display'] as num?) ?? 0).toInt(),
      totalStok: ((json['total_stok'] as num?) ?? 0).toInt(),
      statusStok: (json['status_stok'] as String?) ?? 'menipis',
    );
  }
}
