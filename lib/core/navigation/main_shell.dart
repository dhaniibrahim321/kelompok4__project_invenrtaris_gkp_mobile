import 'package:flutter/material.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/opname/presentation/pages/opname_page.dart';
import '../../features/transaksi/presentation/pages/transaksi_hub_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/core_widgets.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(onNavigateTab: _onTabSelected),
      _ModulePlaceholderPage(
        title: 'Stok Barang',
        moduleName: 'Stok Barang & Detail Kloter FEFO',
        ownerLabel: 'Indra • branch feat/stok-barang',
        icon: Icons.inventory_2_outlined,
      ),
      TransaksiHubScreen(),
      OpnamePage(),
      _ModulePlaceholderPage(
        title: 'Kelola Barang',
        moduleName: 'Kelola Master Produk',
        ownerLabel: 'Aiko • branch feat/kelola-barang',
        icon: Icons.category_outlined,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Stok',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              selectedIcon: Icon(Icons.swap_horiz_rounded),
              label: 'Transaksi',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check_rounded),
              label: 'Opname',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category_rounded),
              label: 'Barang',
            ),
          ],
        ),
      ),
    );
  }
}

class _ModulePlaceholderPage extends StatelessWidget {
  const _ModulePlaceholderPage({
    required this.title,
    required this.moduleName,
    required this.ownerLabel,
    required this.icon,
  });

  final String title;
  final String moduleName;
  final String ownerLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(
        icon: icon,
        title: moduleName,
        subtitle: 'Slot modul siap dikerjakan ($ownerLabel).',
      ),
    );
  }
}
