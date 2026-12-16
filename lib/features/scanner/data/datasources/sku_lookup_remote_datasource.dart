import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../models/scanned_product_model.dart';

abstract interface class SkuLookupRemoteDataSource {
  Future<ScannedProductModel?> findBarangBySku(String sku);
}

class SkuLookupRemoteDataSourceImpl implements SkuLookupRemoteDataSource {
  const SkuLookupRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<ScannedProductModel?> findBarangBySku(String sku) async {
    final normalizedSku = sku.trim();
    if (normalizedSku.isEmpty) {
      throw const ValidationException('Kode SKU tidak boleh kosong.');
    }

    try {
      final response = await _client
          .from('barang')
          .select('id, sku, nama_barang, brand, varian, foto_url')
          .eq('sku', normalizedSku)
          .eq('is_deleted', false)
          .maybeSingle();

      if (response == null) return null;
      return ScannedProductModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Gagal mencari barang berdasarkan SKU: $e');
    }
  }
}
