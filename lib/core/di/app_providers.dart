import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../../features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/usecases/get_dashboard_data.dart';
import '../../features/dashboard/presentation/providers/dashboard_provider.dart';
import '../../features/opname/data/datasources/opname_remote_datasource.dart';
import '../../features/opname/data/repositories/opname_repository_impl.dart';
import '../../features/opname/domain/usecases/get_kloter_opname_options.dart';
import '../../features/opname/domain/usecases/get_riwayat_opname.dart';
import '../../features/opname/domain/usecases/simpan_opname.dart';
import '../../features/opname/presentation/providers/opname_provider.dart';
import '../../features/scanner/data/datasources/sku_lookup_remote_datasource.dart';
import '../../features/scanner/data/repositories/scanner_repository_impl.dart';
import '../../features/scanner/domain/usecases/find_barang_by_sku.dart';
import '../config/supabase_config.dart';

/// Pusat Dependency Injection (DI) aplikasi menggunakan `MultiProvider`.
///
/// Aturan Clean Architecture:
/// Setiap fitur merakit `RemoteDataSource -> RepositoryImpl -> UseCase -> Provider`
/// di sini agar `presentation/` tidak pernah mengakses `SupabaseClient` secara langsung.
///
/// Daftarkan provider tiap anggota sesuai slot berikut saat fitur selesai:
/// - Dhani : AuthProvider (`feat/auth`), BarangMasukProvider (`feat/barang-masuk`)
/// - Nawaf : Scanner (`feat/barcode-scanner`), DashboardProvider (`feat/dashboard`), OpnameProvider (`feat/stock-opname`)
/// - Aiko  : BarangProvider (`feat/kelola-barang`), PergerakanProvider (`feat/pergerakan-barang`)
/// - Indra : StokProvider (`feat/stok-barang`), PenguranganProvider (`feat/pengurangan-stok`), RiwayatProvider (`feat/riwayat`)
List<SingleChildWidget> buildAppProviders() {
  return <SingleChildWidget>[
    Provider<FindBarangBySku>(
      create: (_) => FindBarangBySku(
        ScannerRepositoryImpl(
          SkuLookupRemoteDataSourceImpl(SupabaseConfig.client),
        ),
      ),
    ),
    ChangeNotifierProvider<DashboardProvider>(
      create: (_) => DashboardProvider(
        getDashboardData: GetDashboardData(
          DashboardRepositoryImpl(
            DashboardRemoteDataSourceImpl(SupabaseConfig.client),
          ),
        ),
      ),
    ),
    ChangeNotifierProvider<OpnameProvider>(
      create: (_) {
        final repo = OpnameRepositoryImpl(
          OpnameRemoteDataSourceImpl(SupabaseConfig.client),
        );
        return OpnameProvider(
          getRiwayatOpname: GetRiwayatOpname(repo),
          getKloterOptions: GetKloterOpnameOptions(repo),
          simpanOpname: SimpanOpname(repo),
        );
      },
    ),
  ];
}
