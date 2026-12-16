import '../../../../core/error/failures.dart';
import '../../domain/entities/scanned_product.dart';
import '../../domain/repositories/scanner_repository.dart';
import '../datasources/sku_lookup_remote_datasource.dart';

class ScannerRepositoryImpl implements ScannerRepository {
  const ScannerRepositoryImpl(this._remoteDataSource);

  final SkuLookupRemoteDataSource _remoteDataSource;

  @override
  Future<ScannedProduct?> findBarangBySku(String sku) async {
    try {
      return await _remoteDataSource.findBarangBySku(sku);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
