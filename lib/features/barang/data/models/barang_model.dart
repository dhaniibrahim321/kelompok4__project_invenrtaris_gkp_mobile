import '../../domain/entities/barang.dart';

class BarangModel extends Barang {
  const BarangModel({
    required super.id,
    required super.sku,
    required super.namaBarang,
    required super.brand,
    required super.varian,
    required super.kategori,
    required super.satuan,
    required super.stokMinimum,
    super.fotoUrl,
    required super.isDeleted,
    required super.createdAt,
  });

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      id: (json['id'] as num).toInt(),
      sku: (json['sku'] as String? ?? '').trim(),
      namaBarang: (json['nama_barang'] as String? ?? '').trim(),
      brand: (json['brand'] as String? ?? '').trim(),
      varian: (json['varian'] as String? ?? '').trim(),
      kategori: (json['kategori'] as String? ?? 'Umum').trim(),
      satuan: (json['satuan'] as String? ?? 'pcs').trim(),
      stokMinimum: (json['stok_minimum'] as num? ?? 10).toInt(),
      fotoUrl: (json['foto_url'] as String?)?.trim(),
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'sku': sku.trim(),
      'nama_barang': namaBarang.trim(),
      'brand': brand.trim(),
      'varian': varian.trim(),
      'kategori': kategori.trim().isEmpty ? 'Umum' : kategori.trim(),
      'satuan': satuan.trim().isEmpty ? 'pcs' : satuan.trim(),
      'stok_minimum': stokMinimum,
      'foto_url': fotoUrl?.trim().isEmpty ?? true ? null : fotoUrl!.trim(),
    };
  }
}
