import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sigkp_mobile/core/navigation/main_shell.dart';
import 'package:sigkp_mobile/core/theme/app_theme.dart';
import 'package:sigkp_mobile/features/auth/domain/entities/user_profile.dart';
import 'package:sigkp_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:sigkp_mobile/features/auth/domain/usecases/get_current_profile.dart';
import 'package:sigkp_mobile/features/auth/domain/usecases/sign_in.dart';
import 'package:sigkp_mobile/features/auth/domain/usecases/sign_out.dart';
import 'package:sigkp_mobile/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:sigkp_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:sigkp_mobile/features/barang/domain/entities/barang.dart';
import 'package:sigkp_mobile/features/barang/domain/entities/barang_params.dart';
import 'package:sigkp_mobile/features/barang/domain/repositories/barang_repository.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/check_sku_exists.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/create_barang.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/get_barang_list.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/soft_delete_barang.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/update_barang.dart';
import 'package:sigkp_mobile/features/barang/domain/usecases/upload_foto_produk.dart';
import 'package:sigkp_mobile/features/barang/presentation/pages/barang_list_page.dart';
import 'package:sigkp_mobile/features/barang/presentation/providers/barang_provider.dart';
import 'package:sigkp_mobile/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:sigkp_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:sigkp_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:sigkp_mobile/features/dashboard/domain/usecases/get_dashboard_data.dart';
import 'package:sigkp_mobile/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:sigkp_mobile/features/opname/domain/entities/opname_kloter_option.dart';
import 'package:sigkp_mobile/features/opname/domain/entities/opname_record.dart';
import 'package:sigkp_mobile/features/opname/domain/entities/simpan_opname_params.dart';
import 'package:sigkp_mobile/features/opname/domain/repositories/opname_repository.dart';
import 'package:sigkp_mobile/features/opname/domain/usecases/get_kloter_opname_options.dart';
import 'package:sigkp_mobile/features/opname/domain/usecases/get_riwayat_opname.dart';
import 'package:sigkp_mobile/features/opname/domain/usecases/simpan_opname.dart';
import 'package:sigkp_mobile/features/opname/presentation/providers/opname_provider.dart';
import 'package:sigkp_mobile/features/riwayat/domain/entities/riwayat_aktivitas.dart';
import 'package:sigkp_mobile/features/riwayat/domain/repositories/riwayat_repository.dart';
import 'package:sigkp_mobile/features/riwayat/domain/usecases/get_riwayat_aktivitas.dart';
import 'package:sigkp_mobile/features/riwayat/presentation/pages/riwayat_page.dart';
import 'package:sigkp_mobile/features/riwayat/presentation/providers/riwayat_provider.dart';
import 'package:sigkp_mobile/features/scanner/domain/entities/scanned_product.dart';
import 'package:sigkp_mobile/features/scanner/domain/repositories/scanner_repository.dart';
import 'package:sigkp_mobile/features/scanner/domain/usecases/find_barang_by_sku.dart';
import 'package:sigkp_mobile/features/stok/domain/entities/kloter_stok.dart';
import 'package:sigkp_mobile/features/stok/domain/entities/stok_produk.dart';
import 'package:sigkp_mobile/features/stok/domain/repositories/stok_repository.dart';
import 'package:sigkp_mobile/features/stok/domain/usecases/get_kloter_by_barang.dart'
    as stok_uc;
import 'package:sigkp_mobile/features/stok/domain/usecases/get_stok_produk_list.dart';
import 'package:sigkp_mobile/features/stok/presentation/pages/stok_list_page.dart';
import 'package:sigkp_mobile/features/stok/presentation/providers/stok_provider.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/entities/barang_masuk_kloter.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/entities/barang_masuk_log.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/entities/barang_masuk_params.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/entities/barang_masuk_produk.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/repositories/barang_masuk_repository.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/usecases/catat_barang_masuk.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/usecases/get_barang_options.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/usecases/get_kloter_by_barang.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/domain/usecases/get_riwayat_barang_masuk.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/presentation/pages/barang_masuk_page.dart';
import 'package:sigkp_mobile/features/transaksi/barang_masuk/presentation/providers/barang_masuk_provider.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/entities/kurangi_stok_params.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/entities/pengurangan_kloter.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/entities/pengurangan_log.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/entities/pengurangan_produk.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/repositories/pengurangan_repository.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/usecases/get_pengurangan_barang_options.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/usecases/get_pengurangan_kloter_by_barang.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/usecases/get_riwayat_pengurangan.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/domain/usecases/kurangi_stok.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/presentation/pages/pengurangan_page.dart';
import 'package:sigkp_mobile/features/transaksi/pengurangan/presentation/providers/pengurangan_provider.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/entities/kloter_gudang.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/entities/pergerakan_log.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/entities/pergerakan_produk.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/entities/pindah_stok_params.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/repositories/pergerakan_repository.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/usecases/get_kloter_gudang_fefo.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/usecases/get_pergerakan_barang_options.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/usecases/get_riwayat_pergerakan.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/domain/usecases/pindah_gudang_ke_display.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/presentation/pages/pergerakan_page.dart';
import 'package:sigkp_mobile/features/transaksi/pergerakan/presentation/providers/pergerakan_provider.dart';
import 'package:sigkp_mobile/main.dart';

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> getDashboardData() async {
    return DashboardData(
      summary: DashboardSummary(
        totalProduk: 0,
        totalStokGudang: 0,
        totalStokDisplay: 0,
        totalStok: 0,
        jumlahMenipis: 0,
        jumlahHabis: 0,
        jumlahHampirEd: 0,
        jumlahKedaluwarsa: 0,
      ),
      peringatanStok: [],
      peringatanEd: [],
      aktivitasTerbaru: [],
    );
  }
}

class _FakeOpnameRepository implements OpnameRepository {
  @override
  Future<List<OpnameKloterOption>> getKloterOptions({String? query}) async => [];

  @override
  Future<List<OpnameRecord>> getRiwayatOpname({String? status}) async => [];

  @override
  Future<void> simpanOpname(SimpanOpnameParams params) async {}
}

class _FakeScannerRepository implements ScannerRepository {
  @override
  Future<ScannedProduct?> findBarangBySku(String sku) async => null;
}

class _FakeBarangMasukRepository implements BarangMasukRepository {
  @override
  Future<BarangMasukResult> catatBarangMasuk(BarangMasukParams params) async {
    return BarangMasukResult(
      idLog: 1,
      idKloter: 1,
      namaKloter: 'Kloter 1',
      stokGudang: params.jumlah,
      stokDisplay: 0,
    );
  }

  @override
  Future<List<BarangMasukProduk>> getBarangOptions({String? query}) async => [];

  @override
  Future<List<BarangMasukKloter>> getKloterByBarang(int idBarang) async => [];

  @override
  Future<List<BarangMasukLog>> getRiwayatBarangMasuk({int limit = 50}) async =>
      [];
}

class _FakeStokRepository implements StokRepository {
  @override
  Future<List<KloterStok>> getKloterByBarang(int idBarang) async => [];

  @override
  Future<List<StokProduk>> getStokProdukList({
    String? query,
    String? statusStok,
  }) async => [];
}

class _FakePenguranganRepository implements PenguranganRepository {
  @override
  Future<List<PenguranganProduk>> getBarangOptions({String? query}) async => [];

  @override
  Future<List<PenguranganKloter>> getKloterByBarang(int idBarang) async => [];

  @override
  Future<List<PenguranganLog>> getRiwayatPengurangan({
    String? alasan,
    int limit = 50,
  }) async => [];

  @override
  Future<KurangiStokResult> kurangiStok(KurangiStokParams params) async {
    return KurangiStokResult(
      idLog: 1,
      idKloter: params.idKloter,
      alasan: params.alasan,
      lokasi: params.lokasi,
      stokGudang: 0,
      stokDisplay: 0,
    );
  }
}

class _FakeRiwayatRepository implements RiwayatRepository {
  @override
  Future<List<RiwayatAktivitas>> getRiwayatAktivitas({
    String? jenis,
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  }) async => [];
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<UserProfile?> getCurrentProfile() async => UserProfile(
    id: 'u-1',
    username: 'admin',
    nama: 'Admin Gudang',
    role: 'admin',
    createdAt: DateTime(2026),
  );

  @override
  Future<UserProfile> signIn({
    required String username,
    required String password,
  }) async => (await getCurrentProfile())!;

  @override
  Future<void> signOut() async {}

  @override
  Stream<bool> watchAuthState() => Stream.value(true);
}

class _FakeBarangRepository implements BarangRepository {
  @override
  Future<Barang> createBarang(CreateBarangParams params) async => Barang(
    id: 1,
    sku: params.sku,
    namaBarang: params.namaBarang,
    brand: params.brand,
    varian: params.varian,
    kategori: params.kategori,
    satuan: params.satuan,
    stokMinimum: params.stokMinimum,
    fotoUrl: params.fotoUrl,
    isDeleted: false,
    createdAt: DateTime(2026),
  );

  @override
  Future<List<Barang>> getBarangList({String? query}) async => [];

  @override
  Future<bool> isSkuExists(String sku, {int? excludeId}) async => false;

  @override
  Future<void> softDeleteBarang(int id) async {}

  @override
  Future<Barang> updateBarang(UpdateBarangParams params) async => Barang(
    id: params.id,
    sku: params.sku,
    namaBarang: params.namaBarang,
    brand: params.brand,
    varian: params.varian,
    kategori: params.kategori,
    satuan: params.satuan,
    stokMinimum: params.stokMinimum,
    fotoUrl: params.fotoUrl,
    isDeleted: false,
    createdAt: DateTime(2026),
  );

  @override
  Future<String> uploadFotoProduk({
    required Uint8List bytes,
    required String fileName,
  }) async => 'https://example.com/$fileName';
}

class _FakePergerakanRepository implements PergerakanRepository {
  @override
  Future<List<PergerakanProduk>> getBarangOptions({String? query}) async => [];

  @override
  Future<List<KloterGudang>> getKloterGudangFefo(int idBarang) async => [];

  @override
  Future<List<PergerakanLog>> getRiwayatPergerakan({int limit = 50}) async =>
      [];

  @override
  Future<PindahStokResult> pindahGudangKeDisplay(
    PindahStokParams params,
  ) async => PindahStokResult(
    idLog: 1,
    idKloter: params.idKloter,
    stokGudang: 0,
    stokDisplay: params.jumlahPindah,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('SigkpApp menampilkan LoginPage saat belum login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(SigkpApp());
    await tester.pumpAndSettle();

    expect(find.text('KELOLA INVENTARIS'), findsOneWidget);
    expect(find.text('GUDANG KOSMETIK PURWOKERTO'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('MainShell menampilkan 6 tab navigasi utama', (
    WidgetTester tester,
  ) async {
    final opnameRepo = _FakeOpnameRepository();
    final stokRepo = _FakeStokRepository();
    final authRepo = _FakeAuthRepository();
    final barangRepo = _FakeBarangRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(
              signInUseCase: SignIn(authRepo),
              signOutUseCase: SignOut(authRepo),
              getCurrentProfileUseCase: GetCurrentProfile(authRepo),
              watchAuthStateUseCase: WatchAuthState(authRepo),
            )..initialize(),
          ),
          ChangeNotifierProvider<DashboardProvider>(
            create: (_) => DashboardProvider(
              getDashboardData: GetDashboardData(_FakeDashboardRepository()),
            ),
          ),
          ChangeNotifierProvider<StokProvider>(
            create: (_) => StokProvider(
              getStokProdukList: GetStokProdukList(stokRepo),
              getKloterByBarang: stok_uc.GetKloterByBarang(stokRepo),
            ),
          ),
          ChangeNotifierProvider<OpnameProvider>(
            create: (_) => OpnameProvider(
              getRiwayatOpname: GetRiwayatOpname(opnameRepo),
              getKloterOptions: GetKloterOpnameOptions(opnameRepo),
              simpanOpname: SimpanOpname(opnameRepo),
            ),
          ),
          ChangeNotifierProvider<BarangProvider>(
            create: (_) => BarangProvider(
              getBarangList: GetBarangList(barangRepo),
              createBarang: CreateBarang(barangRepo),
              updateBarang: UpdateBarang(barangRepo),
              softDeleteBarang: SoftDeleteBarang(barangRepo),
              checkSkuExists: CheckSkuExists(barangRepo),
              uploadFotoProduk: UploadFotoProduk(barangRepo),
            ),
          ),
          ChangeNotifierProvider<RiwayatProvider>(
            create: (_) => RiwayatProvider(
              getRiwayatAktivitas: GetRiwayatAktivitas(_FakeRiwayatRepository()),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MainShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Kelola Produk'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('Stok Opname'), findsOneWidget);
    expect(find.text('Riwayat'), findsWidgets);
  });

  testWidgets('BarangMasukPage menampilkan form catat masuk dan tab riwayat', (
    WidgetTester tester,
  ) async {
    final repo = _FakeBarangMasukRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider<BarangMasukProvider>(
        create: (_) => BarangMasukProvider(
          getBarangOptions: GetBarangOptions(repo),
          getKloterByBarang: GetKloterByBarang(repo),
          catatBarangMasuk: CatatBarangMasuk(repo),
          getRiwayatBarangMasuk: GetRiwayatBarangMasuk(repo),
          findBarangBySku: FindBarangBySku(_FakeScannerRepository()),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: BarangMasukPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barang Masuk Gudang'), findsOneWidget);
    expect(find.text('Catat Masuk'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Kloter Baru'), findsOneWidget);
    expect(find.text('Kloter Existing'), findsOneWidget);
    expect(find.text('Simpan Barang Masuk'), findsOneWidget);
  });

  testWidgets('StokListPage menampilkan ringkasan dan filter status stok', (
    WidgetTester tester,
  ) async {
    final repo = _FakeStokRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider<StokProvider>(
        create: (_) => StokProvider(
          getStokProdukList: GetStokProdukList(repo),
          getKloterByBarang: stok_uc.GetKloterByBarang(repo),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: StokListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stok Barang'), findsOneWidget);
    expect(find.text('Produk Aktif'), findsOneWidget);
    expect(find.text('Semua (0)'), findsOneWidget);
    expect(find.text('Menipis (0)'), findsOneWidget);
  });

  testWidgets('PenguranganPage menampilkan form terjual/return dan riwayat', (
    WidgetTester tester,
  ) async {
    final repo = _FakePenguranganRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider<PenguranganProvider>(
        create: (_) => PenguranganProvider(
          getBarangOptions: GetPenguranganBarangOptions(repo),
          getKloterByBarang: GetPenguranganKloterByBarang(repo),
          kurangiStok: KurangiStok(repo),
          getRiwayatPengurangan: GetRiwayatPengurangan(repo),
          findBarangBySku: FindBarangBySku(_FakeScannerRepository()),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: PenguranganPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengurangan Stok'), findsOneWidget);
    expect(find.text('Catat Pengurangan'), findsOneWidget);
    expect(find.text('Terjual'), findsOneWidget);
    expect(find.text('Return'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Pengurangan Stok'), findsOneWidget);
  });

  testWidgets('RiwayatPage menampilkan filter jenis dan rentang tanggal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<RiwayatProvider>(
        create: (_) => RiwayatProvider(
          getRiwayatAktivitas: GetRiwayatAktivitas(_FakeRiwayatRepository()),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: RiwayatPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Aktivitas'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Barang Masuk'), findsOneWidget);
    expect(find.text('Filter Rentang Tanggal'), findsOneWidget);
  });

  testWidgets('BarangListPage menampilkan katalog master barang dan tombol tambah', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository();
    final barangRepo = _FakeBarangRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(
              signInUseCase: SignIn(authRepo),
              signOutUseCase: SignOut(authRepo),
              getCurrentProfileUseCase: GetCurrentProfile(authRepo),
              watchAuthStateUseCase: WatchAuthState(authRepo),
            )..initialize(),
          ),
          ChangeNotifierProvider<BarangProvider>(
            create: (_) => BarangProvider(
              getBarangList: GetBarangList(barangRepo),
              createBarang: CreateBarang(barangRepo),
              updateBarang: UpdateBarang(barangRepo),
              softDeleteBarang: SoftDeleteBarang(barangRepo),
              checkSkuExists: CheckSkuExists(barangRepo),
              uploadFotoProduk: UploadFotoProduk(barangRepo),
            ),
          ),
          ChangeNotifierProvider<RiwayatProvider>(
            create: (_) => RiwayatProvider(
              getRiwayatAktivitas: GetRiwayatAktivitas(_FakeRiwayatRepository()),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: BarangListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kelola Barang'), findsOneWidget);
    expect(find.text('Tambah Barang'), findsOneWidget);
    expect(find.text('0 SKU'), findsOneWidget);
  });

  testWidgets('PergerakanPage menampilkan form pindah display FEFO dan riwayat', (
    WidgetTester tester,
  ) async {
    final repo = _FakePergerakanRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider<PergerakanProvider>(
        create: (_) => PergerakanProvider(
          getBarangOptions: GetPergerakanBarangOptions(repo),
          getKloterGudangFefo: GetKloterGudangFefo(repo),
          pindahGudangKeDisplay: PindahGudangKeDisplay(repo),
          getRiwayatPergerakan: GetRiwayatPergerakan(repo),
          findBarangBySku: FindBarangBySku(_FakeScannerRepository()),
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: PergerakanPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pindah Gudang ke Display'), findsOneWidget);
    expect(find.text('Pindah Display'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('Pindahkan ke Display'), findsOneWidget);
  });
}
