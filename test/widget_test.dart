import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigkp_mobile/core/navigation/main_shell.dart';
import 'package:sigkp_mobile/core/theme/app_theme.dart';
import 'package:sigkp_mobile/main.dart';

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
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MainShell(),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Opname'), findsOneWidget);
    expect(find.text('Barang'), findsOneWidget);
  });
}
