import '../../domain/entities/scanned_product.dart';

/// Model data untuk memetakan baris tabel `barang` dari Supabase ke [ScannedProduct].
class ScannedProductModel extends ScannedProduct {
  const ScannedProductModel({
    required super.id,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.varian,
    super.fotoUrl,
  });

  factory ScannedProductModel.fromJson(Map<String, dynamic> json) {
    return ScannedProductModel(
      id: (json['id'] as num).toInt(),
      sku: (json['sku'] as String?) ?? '',
      namaBarang: (json['nama_barang'] as String?) ?? '',
      brand: (json['brand'] as String?) ?? '',
      varian: (json['varian'] as String?) ?? '',
      fotoUrl: json['foto_url'] as String?,
    );
  }
}
