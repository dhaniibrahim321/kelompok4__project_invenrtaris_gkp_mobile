import 'dart:typed_data';

import '../../../../core/error/failures.dart';
import '../../domain/entities/barang.dart';
import '../../domain/entities/barang_params.dart';
import '../../domain/repositories/barang_repository.dart';
import '../datasources/barang_remote_datasource.dart';

final class BarangRepositoryImpl implements BarangRepository {
  BarangRepositoryImpl(this._remoteDataSource);

  final BarangRemoteDataSource _remoteDataSource;

  @override
  Future<List<Barang>> getBarangList({String? query}) async {
    try {
      return await _remoteDataSource.getBarangList(query: query);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<bool> isSkuExists(String sku, {int? excludeId}) async {
    try {
      return await _remoteDataSource.isSkuExists(sku, excludeId: excludeId);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<Barang> createBarang(CreateBarangParams params) async {
    try {
      return await _remoteDataSource.createBarang(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<Barang> updateBarang(UpdateBarangParams params) async {
    try {
      return await _remoteDataSource.updateBarang(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<void> softDeleteBarang(int id) async {
    try {
      await _remoteDataSource.softDeleteBarang(id);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<String> uploadFotoProduk({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      return await _remoteDataSource.uploadFotoProduk(
        bytes: bytes,
        fileName: fileName,
      );
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
