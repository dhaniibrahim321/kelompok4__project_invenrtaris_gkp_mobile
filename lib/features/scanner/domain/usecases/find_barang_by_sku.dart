import '../../../../core/usecases/usecase.dart';
import '../entities/scanned_product.dart';
import '../repositories/scanner_repository.dart';

/// UseCase untuk mencari produk aktif di database berdasarkan kode SKU hasil scan.
class FindBarangBySku implements UseCase<ScannedProduct?, String> {
  const FindBarangBySku(this._repository);

  final ScannerRepository _repository;

  @override
  Future<ScannedProduct?> call(String sku) {
    return _repository.findBarangBySku(sku);
  }
}
