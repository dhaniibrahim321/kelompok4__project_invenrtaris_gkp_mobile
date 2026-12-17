import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/formatters.dart';
import '../models/riwayat_aktivitas_model.dart';

abstract interface class RiwayatRemoteDataSource {
  Future<List<RiwayatAktivitasModel>> getRiwayatAktivitas({
    String? jenis,
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  });
}

final class RiwayatRemoteDataSourceImpl implements RiwayatRemoteDataSource {
  RiwayatRemoteDataSourceImpl([this._client]);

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
  Future<List<RiwayatAktivitasModel>> getRiwayatAktivitas({
    String? jenis,
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  }) async {
    try {
      var req = _supabase.from('v_aktivitas_terbaru').select();

      final normalizedJenis = jenis?.trim().toLowerCase();
      if (normalizedJenis != null &&
          normalizedJenis.isNotEmpty &&
          normalizedJenis != 'semua') {
        req = req.eq('jenis', normalizedJenis);
      }

      if (startDate != null) {
        req = req.gte('tanggal', AppFormatters.formatIsoDate(startDate));
      }
      if (endDate != null) {
        req = req.lte('tanggal', AppFormatters.formatIsoDate(endDate));
      }

      final keyword = query?.trim() ?? '';
      if (keyword.isNotEmpty) {
        final escaped = keyword.replaceAll(',', ' ');
        req = req.or(
          'nama_barang.ilike.%$escaped%,sku.ilike.%$escaped%,nama_kloter.ilike.%$escaped%,nama_petugas.ilike.%$escaped%',
        );
      }

      final rows = await req
          .order('tanggal', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit);

      return (rows as List<dynamic>)
          .map(
            (e) => RiwayatAktivitasModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _rethrowMapped(e, 'Gagal memuat riwayat aktivitas');
    }
  }
}
