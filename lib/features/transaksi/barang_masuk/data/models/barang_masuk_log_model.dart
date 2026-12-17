import '../../domain/entities/barang_masuk_log.dart';

final class BarangMasukLogModel extends BarangMasukLog {
  BarangMasukLogModel({
    required super.id,
    required super.idKloter,
    required super.sku,
    required super.namaBarang,
    required super.satuan,
    required super.namaKloter,
    required super.jumlah,
    required super.tanggalMasuk,
    required super.namaPetugas,
    required super.createdAt,
    super.tanggalKedaluwarsa,
    super.lokasiRak,
    super.catatan,
  });

  factory BarangMasukLogModel.fromJson(Map<String, dynamic> json) {
    final kloter = json['kloter_stok'] as Map<String, dynamic>?;
    final barang = kloter?['barang'] as Map<String, dynamic>?;
    final profile = json['profiles'] as Map<String, dynamic>?;

    return BarangMasukLogModel(
      id: (json['id'] as num).toInt(),
      idKloter: (json['id_kloter'] as num).toInt(),
      sku: (barang?['sku'] as String? ?? '-').trim(),
      namaBarang: (barang?['nama_barang'] as String? ?? 'Produk').trim(),
      satuan: (barang?['satuan'] as String? ?? 'pcs').trim(),
      namaKloter: (kloter?['nama_kloter'] as String? ?? '-').trim(),
      jumlah: (json['jumlah'] as num? ?? 0).toInt(),
      tanggalMasuk:
          DateTime.tryParse(json['tanggal_masuk'] as String? ?? '') ??
              DateTime.now(),
      tanggalKedaluwarsa: kloter?['tanggal_kedaluwarsa'] != null
          ? DateTime.tryParse(kloter!['tanggal_kedaluwarsa'] as String)
          : null,
      lokasiRak: (json['lokasi_rak'] as String?)?.trim(),
      catatan: (json['catatan'] as String?)?.trim(),
      namaPetugas: (profile?['nama'] as String? ?? 'Petugas').trim(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
