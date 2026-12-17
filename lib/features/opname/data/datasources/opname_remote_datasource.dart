import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/simpan_opname_params.dart';
import '../models/opname_kloter_option_model.dart';
import '../models/opname_record_model.dart';

abstract interface class OpnameRemoteDataSource {
  Future<List<OpnameRecordModel>> getRiwayatOpname({String? status});
  Future<List<OpnameKloterOptionModel>> getKloterOptions({String? query});
  Future<void> simpanOpname(SimpanOpnameParams params);
}

class OpnameRemoteDataSourceImpl implements OpnameRemoteDataSource {
  const OpnameRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<OpnameRecordModel>> getRiwayatOpname({String? status}) async {
    try {
      var request = _client.from('stok_opname').select(
            'id, id_kloter, lokasi, tanggal_opname, stok_sistem, stok_fisik, selisih, status, catatan, created_at, '
            'kloter_stok!inner(nama_kloter, barang!inner(sku, nama_barang)), '
            'profiles!inner(nama)',
          );

      if (status != null && status.isNotEmpty && status != 'semua') {
        request = request.eq('status', status);
      }

      final rows = await request
          .order('tanggal_opname', ascending: false)
          .order('created_at', ascending: false)
          .limit(50);

      return (rows as List<dynamic>)
          .map(
            (e) => OpnameRecordModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Gagal memuat riwayat opname: $e');
    }
  }

  @override
  Future<List<OpnameKloterOptionModel>> getKloterOptions({
    String? query,
  }) async {
    try {
      final rows = await _client
          .from('kloter_stok')
          .select(
            'id, id_barang, nama_kloter, tanggal_kedaluwarsa, stok_gudang, stok_display, '
            'barang!inner(sku, nama_barang, is_deleted)',
          )
          .eq('is_deleted', false)
          .eq('barang.is_deleted', false)
          .order('tanggal_kedaluwarsa', ascending: true)
          .limit(100);

      final all = (rows as List<dynamic>)
          .map(
            (e) => OpnameKloterOptionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();

      final q = query?.trim().toLowerCase() ?? '';
      if (q.isEmpty) return all;

      return all
          .where(
            (item) =>
                item.sku.toLowerCase().contains(q) ||
                item.namaBarang.toLowerCase().contains(q) ||
                item.namaKloter.toLowerCase().contains(q),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Gagal memuat daftar kloter: $e');
    }
  }

  @override
  Future<void> simpanOpname(SimpanOpnameParams params) async {
    try {
      await _client.rpc(
        'rpc_simpan_opname',
        params: {
          'p_id_kloter': params.idKloter,
          'p_stok_fisik': params.stokFisik,
          'p_lokasi': params.lokasi,
          'p_tanggal_opname': AppFormatters.formatIsoDate(params.tanggalOpname),
          'p_terapkan_ke_stok': params.terapkanKeStok,
          'p_catatan': params.catatan,
        },
      );
    } on PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Gagal menyimpan stock opname: $e');
    }
  }
}
