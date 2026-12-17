import '../../domain/entities/barang_masuk_kloter.dart';

final class BarangMasukKloterModel extends BarangMasukKloter {
  BarangMasukKloterModel({
    required super.id,
    required super.idBarang,
    required super.namaKloter,
    required super.tanggalKedaluwarsa,
    required super.stokGudang,
    required super.stokDisplay,
    super.lokasiRak,
  });

  factory BarangMasukKloterModel.fromJson(Map<String, dynamic> json) {
    return BarangMasukKloterModel(
      id: (json['id'] as num).toInt(),
      idBarang: (json['id_barang'] as num).toInt(),
      namaKloter: (json['nama_kloter'] as String? ?? '').trim(),
      tanggalKedaluwarsa:
          DateTime.tryParse(json['tanggal_kedaluwarsa'] as String? ?? '') ??
              DateTime.now(),
      stokGudang: (json['stok_gudang'] as num? ?? 0).toInt(),
      stokDisplay: (json['stok_display'] as num? ?? 0).toInt(),
      lokasiRak: (json['lokasi_rak'] as String?)?.trim(),
    );
  }
}
