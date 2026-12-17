import '../../domain/entities/pengurangan_log.dart';

class PenguranganLogModel extends PenguranganLog {
  const PenguranganLogModel({
    required super.id,
    required super.idKloter,
    required super.namaKloter,
    required super.sku,
    required super.namaBarang,
    required super.satuan,
    required super.alasan,
    required super.lokasi,
    required super.jumlah,
    required super.tanggal,
    super.catatan,
    required super.namaPetugas,
    required super.createdAt,
  });

  factory PenguranganLogModel.fromJson(Map<String, dynamic> json) {
    final kloter = json['kloter_stok'] as Map<String, dynamic>?;
    final barang = kloter?['barang'] as Map<String, dynamic>?;
    final profile = json['profiles'] as Map<String, dynamic>?;

    return PenguranganLogModel(
      id: (json['id'] as num).toInt(),
      idKloter: (json['id_kloter'] as num).toInt(),
      namaKloter: (kloter?['nama_kloter'] as String? ?? '-').trim(),
      sku: (barang?['sku'] as String? ?? '-').trim(),
      namaBarang: (barang?['nama_barang'] as String? ?? '-').trim(),
      satuan: (barang?['satuan'] as String? ?? 'pcs').trim(),
      alasan: (json['alasan'] as String? ?? 'terjual').trim().toLowerCase(),
      lokasi: (json['lokasi'] as String? ?? 'display').trim().toLowerCase(),
      jumlah: (json['jumlah'] as num? ?? 0).toInt(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      catatan: (json['catatan'] as String?)?.trim(),
      namaPetugas: (profile?['nama'] as String? ?? 'Petugas').trim(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
