import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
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
  ];
}
