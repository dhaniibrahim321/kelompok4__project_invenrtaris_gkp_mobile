import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/formatters.dart';
import '../../domain/entities/barang_masuk_params.dart';
import '../models/barang_masuk_kloter_model.dart';
import '../models/barang_masuk_log_model.dart';
import '../models/barang_masuk_produk_model.dart';

abstract interface class BarangMasukRemoteDataSource {
  Future<List<BarangMasukProdukModel>> getBarangOptions({String? query});

  Future<List<BarangMasukKloterModel>> getKloterByBarang(int idBarang);

  Future<BarangMasukResult> catatBarangMasuk(BarangMasukParams params);

  Future<List<BarangMasukLogModel>> getRiwayatBarangMasuk({int limit = 50});
}

final class BarangMasukRemoteDataSourceImpl
    implements BarangMasukRemoteDataSource {
  BarangMasukRemoteDataSourceImpl([this._client]);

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
  Future<List<BarangMasukProdukModel>> getBarangOptions({String? query}) async {
    try {
      final keyword = query?.trim() ?? '';
      var req = _supabase
          .from('barang')
          .select('id, sku, nama_barang, brand, varian, satuan')
          .eq('is_deleted', false);

      if (keyword.isNotEmpty) {
        final escaped = keyword.replaceAll(',', ' ');
        req = req.or(
          'nama_barang.ilike.%$escaped%,sku.ilike.%$escaped%,brand.ilike.%$escaped%',
        );
      }

      final rows = await req.order('nama_barang', ascending: true).limit(100);
      return (rows as List<dynamic>)
          .map((e) => BarangMasukProdukModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar barang');
    }
  }

  @override
  Future<List<BarangMasukKloterModel>> getKloterByBarang(int idBarang) async {
    try {
      final rows = await _supabase
          .from('kloter_stok')
          .select(
            'id, id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, stok_gudang, stok_display',
          )
          .eq('id_barang', idBarang)
          .eq('is_deleted', false)
          .order('tanggal_kedaluwarsa', ascending: true);

      return (rows as List<dynamic>)
          .map((e) => BarangMasukKloterModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar kloter');
    }
  }

  @override
  Future<BarangMasukResult> catatBarangMasuk(BarangMasukParams params) async {
    try {
      final payload = <String, dynamic>{
        'p_id_barang': params.idBarang,
        'p_jumlah': params.jumlah,
        'p_tanggal_masuk': AppFormatters.formatIsoDate(params.tanggalMasuk),
        'p_id_kloter': params.idKloter,
        'p_nama_kloter': params.namaKloter?.trim().isEmpty ?? true
            ? null
            : params.namaKloter!.trim(),
        'p_tanggal_kedaluwarsa': params.tanggalKedaluwarsa == null
            ? null
            : AppFormatters.formatIsoDate(params.tanggalKedaluwarsa!),
        'p_lokasi_rak': params.lokasiRak?.trim().isEmpty ?? true
            ? null
            : params.lokasiRak!.trim(),
        'p_catatan': params.catatan?.trim().isEmpty ?? true
            ? null
            : params.catatan!.trim(),
      };

      final response = await _supabase.rpc('rpc_barang_masuk', params: payload);
      final map = Map<String, dynamic>.from(response as Map);

      return BarangMasukResult(
        idLog: (map['id_log'] as num).toInt(),
        idKloter: (map['id_kloter'] as num).toInt(),
        namaKloter: (map['nama_kloter'] as String? ?? '').trim(),
        stokGudang: (map['stok_gudang'] as num? ?? 0).toInt(),
        stokDisplay: (map['stok_display'] as num? ?? 0).toInt(),
      );
    } catch (e) {
      _rethrowMapped(e, 'Gagal mencatat barang masuk');
    }
  }

  @override
  Future<List<BarangMasukLogModel>> getRiwayatBarangMasuk({
    int limit = 50,
  }) async {
    try {
      final rows = await _supabase
          .from('log_barang_masuk')
          .select(
            'id, id_kloter, jumlah, tanggal_masuk, lokasi_rak, catatan, created_at, '
            'kloter_stok(nama_kloter, tanggal_kedaluwarsa, barang(sku, nama_barang, satuan)), '
            'profiles(nama)',
          )
          .order('tanggal_masuk', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit);

      return (rows as List<dynamic>)
          .map((e) => BarangMasukLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat riwayat barang masuk');
    }
  }
}
