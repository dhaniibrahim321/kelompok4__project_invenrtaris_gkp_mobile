import '../../domain/entities/kloter_stok.dart';

class KloterStokModel extends KloterStok {
  const KloterStokModel({
    required super.id,
    required super.idBarang,
    required super.namaKloter,
    required super.tanggalKedaluwarsa,
    super.lokasiRak,
    required super.jumlahAwal,
    required super.stokGudang,
    required super.stokDisplay,
  });

  factory KloterStokModel.fromJson(Map<String, dynamic> json) {
    return KloterStokModel(
      id: (json['id'] as num).toInt(),
      idBarang: (json['id_barang'] as num).toInt(),
      namaKloter: (json['nama_kloter'] as String? ?? '').trim(),
      tanggalKedaluwarsa: DateTime.parse(json['tanggal_kedaluwarsa'] as String),
      lokasiRak: (json['lokasi_rak'] as String?)?.trim(),
      jumlahAwal: (json['jumlah_awal'] as num? ?? 0).toInt(),
      stokGudang: (json['stok_gudang'] as num? ?? 0).toInt(),
      stokDisplay: (json['stok_display'] as num? ?? 0).toInt(),
    );
  }
}
