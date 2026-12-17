import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/formatters.dart';
import '../../domain/entities/pindah_stok_params.dart';
import '../models/kloter_gudang_model.dart';
import '../models/pergerakan_log_model.dart';
import '../models/pergerakan_produk_model.dart';

abstract interface class PergerakanRemoteDataSource {
  Future<List<PergerakanProdukModel>> getBarangOptions({String? query});

  Future<List<KloterGudangModel>> getKloterGudangFefo(int idBarang);

  Future<PindahStokResult> pindahGudangKeDisplay(PindahStokParams params);

  Future<List<PergerakanLogModel>> getRiwayatPergerakan({int limit = 50});
}

final class PergerakanRemoteDataSourceImpl
    implements PergerakanRemoteDataSource {
  PergerakanRemoteDataSourceImpl([this._client]);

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
  Future<List<PergerakanProdukModel>> getBarangOptions({String? query}) async {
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
            (e) => PergerakanProdukModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat daftar produk');
    }
  }

  @override
  Future<List<KloterGudangModel>> getKloterGudangFefo(int idBarang) async {
    try {
      final rows = await _supabase
          .from('kloter_stok')
          .select(
            'id, id_barang, nama_kloter, tanggal_kedaluwarsa, lokasi_rak, stok_gudang, stok_display',
          )
          .eq('id_barang', idBarang)
          .eq('is_deleted', false)
          .gt('stok_gudang', 0)
          .order('tanggal_kedaluwarsa', ascending: true);

      return (rows as List<dynamic>)
          .map((e) => KloterGudangModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat kloter gudang');
    }
  }

  @override
  Future<PindahStokResult> pindahGudangKeDisplay(
    PindahStokParams params,
  ) async {
    try {
      final payload = <String, dynamic>{
        'p_id_kloter': params.idKloter,
        'p_jumlah_pindah': params.jumlahPindah,
        'p_tanggal_pindah': AppFormatters.formatIsoDate(params.tanggalPindah),
        'p_letak_rak': params.letakRak?.trim().isEmpty ?? true
            ? null
            : params.letakRak!.trim(),
        'p_catatan': params.catatan?.trim().isEmpty ?? true
            ? null
            : params.catatan!.trim(),
      };

      final response = await _supabase.rpc(
        'rpc_pindah_gudang_ke_display',
        params: payload,
      );
      final map = Map<String, dynamic>.from(response as Map);

      return PindahStokResult(
        idLog: (map['id_log'] as num).toInt(),
        idKloter: (map['id_kloter'] as num).toInt(),
        stokGudang: (map['stok_gudang'] as num? ?? 0).toInt(),
        stokDisplay: (map['stok_display'] as num? ?? 0).toInt(),
      );
    } catch (e) {
      _rethrowMapped(e, 'Gagal memindahkan stok ke display');
    }
  }

  @override
  Future<List<PergerakanLogModel>> getRiwayatPergerakan({
    int limit = 50,
  }) async {
    try {
      final rows = await _supabase
          .from('log_pergerakan')
          .select(
            'id, id_kloter, jumlah_pindah, tanggal_pindah, letak_rak, catatan, created_at, '
            'kloter_stok(nama_kloter, barang(sku, nama_barang, satuan)), '
            'profiles(nama)',
          )
          .order('tanggal_pindah', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit);

      return (rows as List<dynamic>)
          .map((e) => PergerakanLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat riwayat perpindahan stok');
    }
  }
}
