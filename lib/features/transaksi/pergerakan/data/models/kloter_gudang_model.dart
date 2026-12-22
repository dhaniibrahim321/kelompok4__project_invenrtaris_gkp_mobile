import '../../domain/entities/kloter_gudang.dart';

class KloterGudangModel extends KloterGudang {
  const KloterGudangModel({
    required super.id,
    required super.idBarang,
    required super.namaKloter,
    required super.tanggalKedaluwarsa,
    super.lokasiRak,
    required super.stokGudang,
    required super.stokDisplay,
  });

  factory KloterGudangModel.fromJson(Map<String, dynamic> json) {
    return KloterGudangModel(
      id: (json['id'] as num).toInt(),
      idBarang: (json['id_barang'] as num).toInt(),
      namaKloter: (json['nama_kloter'] as String? ?? '').trim(),
      tanggalKedaluwarsa: DateTime.parse(json['tanggal_kedaluwarsa'] as String),
      lokasiRak: (json['lokasi_rak'] as String?)?.trim(),
      stokGudang: (json['stok_gudang'] as num? ?? 0).toInt(),
      stokDisplay: (json['stok_display'] as num? ?? 0).toInt(),
    );
  }
}
