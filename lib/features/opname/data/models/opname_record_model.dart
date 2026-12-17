import '../../domain/entities/opname_record.dart';

class OpnameRecordModel extends OpnameRecord {
  const OpnameRecordModel({
    required super.id,
    required super.idKloter,
    required super.sku,
    required super.namaBarang,
    required super.namaKloter,
    required super.lokasi,
    required super.tanggalOpname,
    required super.stokSistem,
    required super.stokFisik,
    required super.selisih,
    required super.status,
    super.catatan,
    required super.namaPetugas,
    required super.createdAt,
  });

  factory OpnameRecordModel.fromJson(Map<String, dynamic> json) {
    final kloter = (json['kloter_stok'] as Map<String, dynamic>?) ?? const {};
    final barang = (kloter['barang'] as Map<String, dynamic>?) ?? const {};
    final profile = (json['profiles'] as Map<String, dynamic>?) ?? const {};

    return OpnameRecordModel(
      id: (json['id'] as num).toInt(),
      idKloter: (json['id_kloter'] as num).toInt(),
      sku: (barang['sku'] as String?) ?? '',
      namaBarang: (barang['nama_barang'] as String?) ?? '',
      namaKloter: (kloter['nama_kloter'] as String?) ?? '',
      lokasi: (json['lokasi'] as String?) ?? 'display',
      tanggalOpname: DateTime.parse(json['tanggal_opname'] as String),
      stokSistem: ((json['stok_sistem'] as num?) ?? 0).toInt(),
      stokFisik: ((json['stok_fisik'] as num?) ?? 0).toInt(),
      selisih: ((json['selisih'] as num?) ?? 0).toInt(),
      status: (json['status'] as String?) ?? 'sesuai',
      catatan: json['catatan'] as String?,
      namaPetugas: (profile['nama'] as String?) ?? '-',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
