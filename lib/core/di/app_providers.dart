import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/get_current_profile.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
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
import '../../features/transaksi/barang_masuk/data/datasources/barang_masuk_remote_datasource.dart';
import '../../features/transaksi/barang_masuk/data/repositories/barang_masuk_repository_impl.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/catat_barang_masuk.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_barang_options.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_kloter_by_barang.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_riwayat_barang_masuk.dart';
import '../../features/transaksi/barang_masuk/presentation/providers/barang_masuk_provider.dart';
import '../config/supabase_config.dart';

List<SingleChildWidget> buildAppProviders() {
  final authDataSource = AuthRemoteDataSourceImpl();
  final authRepository = AuthRepositoryImpl(authDataSource);

  return <SingleChildWidget>[
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(
        signInUseCase: SignIn(authRepository),
        signOutUseCase: SignOut(authRepository),
        getCurrentProfileUseCase: GetCurrentProfile(authRepository),
        watchAuthStateUseCase: WatchAuthState(authRepository),
      )..initialize(),
    ),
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
    ChangeNotifierProvider<BarangMasukProvider>(
      create: (context) {
        final repo = BarangMasukRepositoryImpl(
          BarangMasukRemoteDataSourceImpl(),
        );
        return BarangMasukProvider(
          getBarangOptions: GetBarangOptions(repo),
          getKloterByBarang: GetKloterByBarang(repo),
          catatBarangMasuk: CatatBarangMasuk(repo),
          getRiwayatBarangMasuk: GetRiwayatBarangMasuk(repo),
          findBarangBySku: context.read<FindBarangBySku>(),
        );
      },
    ),
  ];
}
