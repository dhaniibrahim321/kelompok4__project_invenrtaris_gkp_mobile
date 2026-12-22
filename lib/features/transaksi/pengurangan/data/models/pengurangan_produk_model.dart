import '../../domain/entities/pengurangan_produk.dart';

class PenguranganProdukModel extends PenguranganProduk {
  const PenguranganProdukModel({
    required super.id,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.varian,
    required super.satuan,
  });

  factory PenguranganProdukModel.fromJson(Map<String, dynamic> json) {
    return PenguranganProdukModel(
      id: (json['id'] as num).toInt(),
      sku: (json['sku'] as String? ?? '').trim(),
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      brand: (json['brand'] as String? ?? '').trim(),
      varian: (json['varian'] as String? ?? '').trim(),
      satuan: (json['satuan'] as String? ?? 'pcs').trim(),
    );
  }
}
