import 'package:flutter/material.dart';
import '../../features/transaksi/presentation/pages/transaksi_hub_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/core_widgets.dart';

/// Kerangka navigasi utama SIGKP Mobile (5 tab NavigationBar).
///
/// Tiap anggota mengganti widget placeholder pada slot tab miliknya
/// setelah modul Clean Architecture di `lib/features/<fitur>/` selesai:
/// - Tab 0 (Beranda)   : Nawaf  (`feat/dashboard`)
/// - Tab 1 (Stok)      : Indra  (`feat/stok-barang`)
/// - Tab 2 (Transaksi) : Hub    (Dhani, Aiko, Indra)
/// - Tab 3 (Opname)    : Nawaf  (`feat/stock-opname`)
/// - Tab 4 (Barang)    : Aiko   (`feat/kelola-barang`)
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
      const _ModulePlaceholderPage(
        title: 'Beranda',
        moduleName: 'Dashboard / Beranda',
        ownerLabel: 'Nawaf • branch feat/dashboard',
        icon: Icons.dashboard_outlined,
      ),
      const _ModulePlaceholderPage(
        title: 'Stok Barang',
        moduleName: 'Stok Barang & Detail Kloter FEFO',
        ownerLabel: 'Indra • branch feat/stok-barang',
        icon: Icons.inventory_2_outlined,
      ),
      const TransaksiHubScreen(),
      const _ModulePlaceholderPage(
        title: 'Stock Opname',
        moduleName: 'Stock Opname & Riwayat',
        ownerLabel: 'Nawaf • branch feat/stock-opname',
        icon: Icons.fact_check_outlined,
      ),
      const _ModulePlaceholderPage(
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
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: const [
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
