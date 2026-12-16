import '../entities/scanned_product.dart';

/// Kontrak repository untuk pencarian master barang berdasarkan SKU hasil scan.
abstract class ScannerRepository {
  Future<ScannedProduct?> findBarangBySku(String sku);
}
