import 'dart:typed_data';

import '../entities/barang.dart';
import '../entities/barang_params.dart';

abstract interface class BarangRepository {
  Future<List<Barang>> getBarangList({String? query});

  Future<bool> isSkuExists(String sku, {int? excludeId});

  Future<Barang> createBarang(CreateBarangParams params);

  Future<Barang> updateBarang(UpdateBarangParams params);

  Future<void> softDeleteBarang(int id);

  Future<String> uploadFotoProduk({
    required Uint8List bytes,
    required String fileName,
  });
}
