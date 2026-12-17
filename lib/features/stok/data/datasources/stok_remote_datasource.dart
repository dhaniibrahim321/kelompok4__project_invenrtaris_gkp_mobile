import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/error/exceptions.dart';
import '../models/kloter_stok_model.dart';
import '../models/stok_produk_model.dart';

abstract interface class StokRemoteDataSource {
  Future<List<StokProdukModel>> getStokProdukList({
    String? query,
    String? statusStok,
  });

  Future<List<KloterStokModel>> getKloterByBarang(int idBarang);
}

final class StokRemoteDataSourceImpl implements StokRemoteDataSource {
  StokRemoteDataSourceImpl([this._client]);

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? SupabaseConfig.client;

  Never _rethrowMapped(Object e, String fallbackMessage) {
    if (e is AppException) throw e;
    if (e is PostgrestException) {
      throw ServerException(e.message, code: e.code);
    }
    final text = e.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup')) {
      throw NetworkException();
    }
    throw ServerException('$fallbackMessage: $text');
  }

  @override
  Future<List<StokProdukModel>> getStokProdukList({
    String? query,
    String? statusStok,
  }) async {
    try {
      var req = _supabase.from('v_stok_produk').select();

      final normalizedStatus = statusStok?.trim().toLowerCase();
      if (normalizedStatus != null &&
          normalizedStatus.isNotEmpty &&
          normalizedStatus != 'semua') {
        req = req.eq('status_stok', normalizedStatus);
      }

      final keyword = query?.trim() ?? '';
      if (keyword.isNotEmpty) {
        final escaped = keyword.replaceAll(',', ' ');
        req = req.or(
          'nama_barang.ilike.%$escaped%,sku.ilike.%$escaped%,brand.ilike.%$escaped%,kategori.ilike.%$escaped%',
        );
      }

      final rows = await req.order('nama_barang', ascending: true);
      return (rows as List<dynamic>)
          .map((e) => StokProdukModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar stok produk');
    }
  }

  @override
  Future<List<KloterStokModel>> getKloterByBarang(int idBarang) async {
    try {
      final rows = await _supabase
          .from('kloter_stok')
          .select(
            'id, id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, jumlah_awal, stok_gudang, stok_display',
          )
          .eq('id_barang', idBarang)
          .eq('is_deleted', false)
          .order('tanggal_kedaluwarsa', ascending: true);

      return (rows as List<dynamic>)
          .map((e) => KloterStokModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar kloter stok');
    }
  }
}
