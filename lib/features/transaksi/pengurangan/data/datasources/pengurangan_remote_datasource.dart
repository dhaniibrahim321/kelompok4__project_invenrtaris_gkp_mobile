import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/formatters.dart';
import '../../domain/entities/kurangi_stok_params.dart';
import '../models/pengurangan_kloter_model.dart';
import '../models/pengurangan_log_model.dart';
import '../models/pengurangan_produk_model.dart';

abstract interface class PenguranganRemoteDataSource {
  Future<List<PenguranganProdukModel>> getBarangOptions({String? query});

  Future<List<PenguranganKloterModel>> getKloterByBarang(int idBarang);

  Future<KurangiStokResult> kurangiStok(KurangiStokParams params);

  Future<List<PenguranganLogModel>> getRiwayatPengurangan({
    String? alasan,
    int limit = 50,
  });
}

final class PenguranganRemoteDataSourceImpl
    implements PenguranganRemoteDataSource {
  PenguranganRemoteDataSourceImpl([this._client]);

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
  Future<List<PenguranganProdukModel>> getBarangOptions({String? query}) async {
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
          .map(
            (e) => PenguranganProdukModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar produk');
    }
  }

  @override
  Future<List<PenguranganKloterModel>> getKloterByBarang(int idBarang) async {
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
          .map(
            (e) => PenguranganKloterModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar kloter');
    }
  }

  @override
  Future<KurangiStokResult> kurangiStok(KurangiStokParams params) async {
    try {
      final payload = <String, dynamic>{
        'p_id_kloter': params.idKloter,
        'p_alasan': params.alasan.trim().toLowerCase(),
        'p_lokasi': params.lokasi.trim().toLowerCase(),
        'p_jumlah': params.jumlah,
        'p_tanggal': AppFormatters.formatIsoDate(params.tanggal),
        'p_catatan': params.catatan?.trim().isEmpty ?? true
            ? null
            : params.catatan!.trim(),
      };

      final response = await _supabase.rpc('rpc_kurangi_stok', params: payload);
      final map = Map<String, dynamic>.from(response as Map);

      return KurangiStokResult(
        idLog: (map['id_log'] as num).toInt(),
        idKloter: (map['id_kloter'] as num).toInt(),
        alasan: (map['alasan'] as String? ?? params.alasan).trim(),
        lokasi: (map['lokasi'] as String? ?? params.lokasi).trim(),
        stokGudang: (map['stok_gudang'] as num? ?? 0).toInt(),
        stokDisplay: (map['stok_display'] as num? ?? 0).toInt(),
      );
    } catch (e) {
      _rethrowMapped(e, 'Gagal mencatat pengurangan stok');
    }
  }

  @override
  Future<List<PenguranganLogModel>> getRiwayatPengurangan({
    String? alasan,
    int limit = 50,
  }) async {
    try {
      var req = _supabase.from('log_pengurangan').select(
        'id, id_kloter, alasan, lokasi, jumlah, tanggal, catatan, created_at, '
        'kloter_stok(nama_kloter, barang(sku, nama_barang, satuan)), '
        'profiles(nama)',
      );

      final normalizedAlasan = alasan?.trim().toLowerCase();
      if (normalizedAlasan != null &&
          normalizedAlasan.isNotEmpty &&
          normalizedAlasan != 'semua') {
        req = req.eq('alasan', normalizedAlasan);
      }

      final rows = await req
          .order('tanggal', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit);

      return (rows as List<dynamic>)
          .map((e) => PenguranganLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat riwayat pengurangan stok');
    }
  }
}
