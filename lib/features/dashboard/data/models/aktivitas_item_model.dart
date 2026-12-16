import '../../domain/entities/aktivitas_item.dart';

class AktivitasItemModel extends AktivitasItem {
  const AktivitasItemModel({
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
    required super.namaPetugas,
    required super.createdAt,
  });

  factory AktivitasItemModel.fromJson(Map<String, dynamic> json) {
    return AktivitasItemModel(
      idLog: (json['id_log'] as String?) ?? '',
      jenis: (json['jenis'] as String?) ?? '',
      idBarang: (json['id_barang'] as num).toInt(),
      sku: (json['sku'] as String?) ?? '',
      namaBarang: (json['nama_barang'] as String?) ?? '',
      idKloter: (json['id_kloter'] as num).toInt(),
      namaKloter: (json['nama_kloter'] as String?) ?? '',
      jumlah: ((json['jumlah'] as num?) ?? 0).toInt(),
      lokasi: (json['lokasi'] as String?) ?? '',
      status: json['status'] as String?,
      tanggal: DateTime.parse(json['tanggal'] as String),
      catatan: json['catatan'] as String?,
      namaPetugas: (json['nama_petugas'] as String?) ?? '-',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
