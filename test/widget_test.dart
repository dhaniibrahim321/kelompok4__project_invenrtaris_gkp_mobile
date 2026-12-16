import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigkp_mobile/main.dart';

void main() {
  testWidgets('SIGKP Mobile renders MainShell with 5 navigation tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SigkpApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Stok'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Opname'), findsOneWidget);
    expect(find.text('Barang'), findsOneWidget);
  });
}
