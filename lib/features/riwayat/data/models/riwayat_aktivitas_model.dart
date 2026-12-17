import '../../domain/entities/riwayat_aktivitas.dart';

class RiwayatAktivitasModel extends RiwayatAktivitas {
  const RiwayatAktivitasModel({
    required super.idLog,
    required super.jenis,
    required super.idBarang,
    required super.sku,
    required super.namaBarang,
    required super.idKloter,
    required super.namaKloter,
    required super.jumlah,
    required super.lokasi,
    super.status,
    required super.tanggal,
    super.catatan,
    required super.userId,
    required super.namaPetugas,
    required super.createdAt,
  });

  factory RiwayatAktivitasModel.fromJson(Map<String, dynamic> json) {
    return RiwayatAktivitasModel(
      idLog: (json['id_log'] as String? ?? '').trim(),
      jenis: (json['jenis'] as String? ?? '').trim().toLowerCase(),
      idBarang: (json['id_barang'] as num? ?? 0).toInt(),
      sku: (json['sku'] as String? ?? '-').trim(),
      namaBarang: (json['nama_barang'] as String? ?? '-').trim(),
      idKloter: (json['id_kloter'] as num? ?? 0).toInt(),
      namaKloter: (json['nama_kloter'] as String? ?? '-').trim(),
      jumlah: (json['jumlah'] as num? ?? 0).toInt(),
      lokasi: (json['lokasi'] as String? ?? '-').trim(),
      status: (json['status'] as String?)?.trim().toLowerCase(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      catatan: (json['catatan'] as String?)?.trim(),
      userId: (json['user_id'] as String? ?? '').trim(),
      namaPetugas: (json['nama_petugas'] as String? ?? 'Petugas').trim(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
