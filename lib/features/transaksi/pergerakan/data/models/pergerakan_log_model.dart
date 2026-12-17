import '../../domain/entities/pergerakan_log.dart';

class PergerakanLogModel extends PergerakanLog {
  const PergerakanLogModel({
    required super.id,
    required super.idKloter,
    required super.namaKloter,
    required super.sku,
    required super.namaBarang,
    required super.satuan,
    required super.jumlahPindah,
    required super.tanggalPindah,
    super.letakRak,
    super.catatan,
    required super.namaPetugas,
    required super.createdAt,
  });

  factory PergerakanLogModel.fromJson(Map<String, dynamic> json) {
    final kloter = json['kloter_stok'] as Map<String, dynamic>?;
    final barang = kloter?['barang'] as Map<String, dynamic>?;
    final profile = json['profiles'] as Map<String, dynamic>?;

    return PergerakanLogModel(
      id: (json['id'] as num).toInt(),
      idKloter: (json['id_kloter'] as num).toInt(),
      namaKloter: (kloter?['nama_kloter'] as String? ?? '-').trim(),
      sku: (barang?['sku'] as String? ?? '-').trim(),
      namaBarang: (barang?['nama_barang'] as String? ?? '-').trim(),
      satuan: (barang?['satuan'] as String? ?? 'pcs').trim(),
      jumlahPindah: (json['jumlah_pindah'] as num? ?? 0).toInt(),
      tanggalPindah: DateTime.parse(json['tanggal_pindah'] as String),
      letakRak: (json['letak_rak'] as String?)?.trim(),
      catatan: (json['catatan'] as String?)?.trim(),
      namaPetugas: (profile?['nama'] as String? ?? 'Petugas').trim(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
