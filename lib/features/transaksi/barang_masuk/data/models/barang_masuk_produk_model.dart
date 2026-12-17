import '../../domain/entities/barang_masuk_produk.dart';

final class BarangMasukProdukModel extends BarangMasukProduk {
  BarangMasukProdukModel({
    required super.id,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.varian,
    required super.satuan,
  });

  factory BarangMasukProdukModel.fromJson(Map<String, dynamic> json) {
    return BarangMasukProdukModel(
      id: (json['id'] as num).toInt(),
      sku: (json['sku'] as String? ?? '').trim(),
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      brand: (json['brand'] as String? ?? '').trim(),
      varian: (json['varian'] as String? ?? '').trim(),
      satuan: (json['satuan'] as String? ?? 'pcs').trim(),
    );
  }
}
