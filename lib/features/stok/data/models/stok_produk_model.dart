import '../../domain/entities/stok_produk.dart';

class StokProdukModel extends StokProduk {
  const StokProdukModel({
    required super.idBarang,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.varian,
    required super.kategori,
    required super.satuan,
    required super.stokMinimum,
    super.fotoUrl,
    required super.totalGudang,
    required super.totalDisplay,
    required super.totalStok,
    required super.jumlahKloterAktif,
    super.edTerdekat,
    required super.statusStok,
  });

  factory StokProdukModel.fromJson(Map<String, dynamic> json) {
    final rawEd = json['ed_terdekat'] as String?;
    return StokProdukModel(
      idBarang: (json['id_barang'] as num).toInt(),
      sku: (json['sku'] as String? ?? '').trim(),
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      brand: (json['brand'] as String? ?? '').trim(),
      varian: (json['varian'] as String? ?? '').trim(),
      kategori: (json['kategori'] as String? ?? 'Umum').trim(),
      satuan: (json['satuan'] as String? ?? 'pcs').trim(),
      stokMinimum: (json['stok_minimum'] as num? ?? 0).toInt(),
      fotoUrl: json['foto_url'] as String?,
      totalGudang: (json['total_gudang'] as num? ?? 0).toInt(),
      totalDisplay: (json['total_display'] as num? ?? 0).toInt(),
      totalStok: (json['total_stok'] as num? ?? 0).toInt(),
      jumlahKloterAktif: (json['jumlah_kloter_aktif'] as num? ?? 0).toInt(),
      edTerdekat: rawEd == null || rawEd.isEmpty
          ? null
          : DateTime.tryParse(rawEd),
      statusStok: (json['status_stok'] as String? ?? 'tersedia').trim(),
    );
  }
}
