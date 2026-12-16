import '../../domain/entities/opname_kloter_option.dart';

class OpnameKloterOptionModel extends OpnameKloterOption {
  const OpnameKloterOptionModel({
    required super.idKloter,
    required super.idBarang,
    required super.sku,
    required super.namaBarang,
    required super.namaKloter,
    required super.tanggalKedaluwarsa,
    required super.stokGudang,
    required super.stokDisplay,
  });

  factory OpnameKloterOptionModel.fromJson(Map<String, dynamic> json) {
    final barang = (json['barang'] as Map<String, dynamic>?) ?? const {};
    return OpnameKloterOptionModel(
      idKloter: (json['id'] as num).toInt(),
      idBarang: (json['id_barang'] as num).toInt(),
      sku: (barang['sku'] as String?) ?? '',
      namaBarang: (barang['nama_barang'] as String?) ?? '',
      namaKloter: (json['nama_kloter'] as String?) ?? '',
      tanggalKedaluwarsa: DateTime.parse(
        json['tanggal_kedaluwarsa'] as String,
      ),
      stokGudang: ((json['stok_gudang'] as num?) ?? 0).toInt(),
      stokDisplay: ((json['stok_display'] as num?) ?? 0).toInt(),
    );
  }
}
