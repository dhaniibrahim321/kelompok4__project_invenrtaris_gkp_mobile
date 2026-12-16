import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sigkp_mobile/core/navigation/main_shell.dart';
import 'package:sigkp_mobile/core/theme/app_theme.dart';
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

void main() {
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

  testWidgets('MainShell menampilkan 5 tab navigasi utama', (
    WidgetTester tester,
  ) async {
    final opnameRepo = _FakeOpnameRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DashboardProvider>(
            create: (_) => DashboardProvider(
              getDashboardData: GetDashboardData(_FakeDashboardRepository()),
            ),
          ),
          ChangeNotifierProvider<OpnameProvider>(
            create: (_) => OpnameProvider(
              getRiwayatOpname: GetRiwayatOpname(opnameRepo),
              getKloterOptions: GetKloterOpnameOptions(opnameRepo),
              simpanOpname: SimpanOpname(opnameRepo),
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

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Opname'), findsOneWidget);
    expect(find.text('Barang'), findsOneWidget);
  });
}
