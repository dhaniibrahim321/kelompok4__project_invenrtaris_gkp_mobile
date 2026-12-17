import 'dart:typed_data';

class CreateBarangParams {
  const CreateBarangParams({
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    required this.kategori,
    required this.satuan,
    required this.stokMinimum,
    this.fotoUrl,
  });

  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String kategori;
  final String satuan;
  final int stokMinimum;
  final String? fotoUrl;
}

class UpdateBarangParams {
  const UpdateBarangParams({
    required this.id,
    required this.sku,
    required this.namaBarang,
    required this.brand,
    required this.varian,
    required this.kategori,
    required this.satuan,
    required this.stokMinimum,
    this.fotoUrl,
  });

  final int id;
  final String sku;
  final String namaBarang;
  final String brand;
  final String varian;
  final String kategori;
  final String satuan;
  final int stokMinimum;
  final String? fotoUrl;
}

class CheckSkuParams {
  const CheckSkuParams({required this.sku, this.excludeId});

  final String sku;
  final int? excludeId;
}

class UploadFotoParams {
  const UploadFotoParams({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}
