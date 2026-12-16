import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/dashboard_data.dart';
import '../models/aktivitas_item_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/peringatan_ed_model.dart';
import '../models/peringatan_stok_model.dart';

abstract interface class DashboardRemoteDataSource {
  Future<DashboardData> getDashboardData();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<DashboardData> getDashboardData() async {
    try {
      final batasEd = AppFormatters.formatIsoDate(
        DateTime.now().add(const Duration(days: 30)),
      );

      final results = await Future.wait<dynamic>([
        _client.rpc(
          'rpc_dashboard_ringkasan',
          params: {'p_batas_kritis': 10, 'p_hari_ed': 30},
        ),
        _client
            .from('v_stok_produk')
            .select()
            .inFilter('status_stok', ['menipis', 'habis'])
            .order('total_stok', ascending: true)
            .limit(10),
        _client
            .from('kloter_stok')
            .select(
              'id, id_barang, nama_kloter, tanggal_kedaluwarsa, stok_gudang, stok_display, barang!inner(sku, nama_barang, is_deleted)',
            )
            .eq('is_deleted', false)
            .eq('barang.is_deleted', false)
            .lte('tanggal_kedaluwarsa', batasEd)
            .or('stok_gudang.gt.0,stok_display.gt.0')
            .order('tanggal_kedaluwarsa', ascending: true)
            .limit(10),
        _client
            .from('v_aktivitas_terbaru')
            .select()
            .order('created_at', ascending: false)
            .limit(10),
      ]);

      final summaryJson = Map<String, dynamic>.from(results[0] as Map);
      final stokRows = (results[1] as List<dynamic>)
          .map((e) => PeringatanStokModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final edRows = (results[2] as List<dynamic>)
          .map((e) => PeringatanEdModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final aktivitasRows = (results[3] as List<dynamic>)
          .map((e) => AktivitasItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      return DashboardData(
        summary: DashboardSummaryModel.fromJson(summaryJson),
        peringatanStok: stokRows,
        peringatanEd: edRows,
        aktivitasTerbaru: aktivitasRows,
      );
    } on PostgrestException catch (e) {
      throw ServerException(e.message, code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Gagal memuat data dashboard: $e');
    }
  }
}
