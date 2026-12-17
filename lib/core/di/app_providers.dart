import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/get_current_profile.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/barang/data/datasources/barang_remote_datasource.dart';
import '../../features/barang/data/repositories/barang_repository_impl.dart';
import '../../features/barang/domain/usecases/check_sku_exists.dart';
import '../../features/barang/domain/usecases/create_barang.dart';
import '../../features/barang/domain/usecases/get_barang_list.dart';
import '../../features/barang/domain/usecases/soft_delete_barang.dart';
import '../../features/barang/domain/usecases/update_barang.dart';
import '../../features/barang/domain/usecases/upload_foto_produk.dart';
import '../../features/barang/presentation/providers/barang_provider.dart';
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
import '../../features/riwayat/data/datasources/riwayat_remote_datasource.dart';
import '../../features/riwayat/data/repositories/riwayat_repository_impl.dart';
import '../../features/riwayat/domain/usecases/get_riwayat_aktivitas.dart';
import '../../features/riwayat/presentation/providers/riwayat_provider.dart';
import '../../features/scanner/data/datasources/sku_lookup_remote_datasource.dart';
import '../../features/scanner/data/repositories/scanner_repository_impl.dart';
import '../../features/scanner/domain/usecases/find_barang_by_sku.dart';
import '../../features/stok/data/datasources/stok_remote_datasource.dart';
import '../../features/stok/data/repositories/stok_repository_impl.dart';
import '../../features/stok/domain/usecases/get_kloter_by_barang.dart'
    as stok_uc;
import '../../features/stok/domain/usecases/get_stok_produk_list.dart';
import '../../features/stok/presentation/providers/stok_provider.dart';
import '../../features/transaksi/barang_masuk/data/datasources/barang_masuk_remote_datasource.dart';
import '../../features/transaksi/barang_masuk/data/repositories/barang_masuk_repository_impl.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/catat_barang_masuk.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_barang_options.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_kloter_by_barang.dart';
import '../../features/transaksi/barang_masuk/domain/usecases/get_riwayat_barang_masuk.dart';
import '../../features/transaksi/barang_masuk/presentation/providers/barang_masuk_provider.dart';
import '../../features/transaksi/pengurangan/data/datasources/pengurangan_remote_datasource.dart';
import '../../features/transaksi/pengurangan/data/repositories/pengurangan_repository_impl.dart';
import '../../features/transaksi/pengurangan/domain/usecases/get_pengurangan_barang_options.dart';
import '../../features/transaksi/pengurangan/domain/usecases/get_pengurangan_kloter_by_barang.dart';
import '../../features/transaksi/pengurangan/domain/usecases/get_riwayat_pengurangan.dart';
import '../../features/transaksi/pengurangan/domain/usecases/kurangi_stok.dart';
import '../../features/transaksi/pengurangan/presentation/providers/pengurangan_provider.dart';
import '../../features/transaksi/pergerakan/data/datasources/pergerakan_remote_datasource.dart';
import '../../features/transaksi/pergerakan/data/repositories/pergerakan_repository_impl.dart';
import '../../features/transaksi/pergerakan/domain/usecases/get_kloter_gudang_fefo.dart';
import '../../features/transaksi/pergerakan/domain/usecases/get_pergerakan_barang_options.dart';
import '../../features/transaksi/pergerakan/domain/usecases/get_riwayat_pergerakan.dart';
import '../../features/transaksi/pergerakan/domain/usecases/pindah_gudang_ke_display.dart';
import '../../features/transaksi/pergerakan/presentation/providers/pergerakan_provider.dart';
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
    ChangeNotifierProvider<StokProvider>(
      create: (_) {
        final repo = StokRepositoryImpl(StokRemoteDataSourceImpl());
        return StokProvider(
          getStokProdukList: GetStokProdukList(repo),
          getKloterByBarang: stok_uc.GetKloterByBarang(repo),
        );
      },
    ),
    ChangeNotifierProvider<PenguranganProvider>(
      create: (context) {
        final repo = PenguranganRepositoryImpl(
          PenguranganRemoteDataSourceImpl(),
        );
        return PenguranganProvider(
          getBarangOptions: GetPenguranganBarangOptions(repo),
          getKloterByBarang: GetPenguranganKloterByBarang(repo),
          kurangiStok: KurangiStok(repo),
          getRiwayatPengurangan: GetRiwayatPengurangan(repo),
          findBarangBySku: context.read<FindBarangBySku>(),
        );
      },
    ),
    ChangeNotifierProvider<RiwayatProvider>(
      create: (_) => RiwayatProvider(
        getRiwayatAktivitas: GetRiwayatAktivitas(
          RiwayatRepositoryImpl(RiwayatRemoteDataSourceImpl()),
        ),
      ),
    ),
    ChangeNotifierProvider<BarangProvider>(
      create: (_) {
        final repo = BarangRepositoryImpl(BarangRemoteDataSourceImpl());
        return BarangProvider(
          getBarangList: GetBarangList(repo),
          createBarang: CreateBarang(repo),
          updateBarang: UpdateBarang(repo),
          softDeleteBarang: SoftDeleteBarang(repo),
          checkSkuExists: CheckSkuExists(repo),
          uploadFotoProduk: UploadFotoProduk(repo),
        );
      },
    ),
    ChangeNotifierProvider<PergerakanProvider>(
      create: (context) {
        final repo = PergerakanRepositoryImpl(
          PergerakanRemoteDataSourceImpl(),
        );
        return PergerakanProvider(
          getBarangOptions: GetPergerakanBarangOptions(repo),
          getKloterGudangFefo: GetKloterGudangFefo(repo),
          pindahGudangKeDisplay: PindahGudangKeDisplay(repo),
          getRiwayatPergerakan: GetRiwayatPergerakan(repo),
          findBarangBySku: context.read<FindBarangBySku>(),
        );
      },
    ),
  ];
}
