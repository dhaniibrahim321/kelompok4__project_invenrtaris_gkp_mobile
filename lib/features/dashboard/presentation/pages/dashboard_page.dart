import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../riwayat/presentation/pages/riwayat_page.dart';
import '../../../scanner/domain/usecases/find_barang_by_sku.dart';
import '../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../../transaksi/barang_masuk/presentation/pages/barang_masuk_page.dart';
import '../../../transaksi/pengurangan/presentation/pages/pengurangan_page.dart';
import '../../../transaksi/pergerakan/presentation/pages/pergerakan_page.dart';
import '../../domain/entities/aktivitas_item.dart';
import '../../domain/entities/peringatan_ed.dart';
import '../../domain/entities/peringatan_stok.dart';
import '../providers/dashboard_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onNavigateTab,
  });

  /// Callback opsional untuk berpindah tab di `MainShell`.
  final ValueChanged<int>? onNavigateTab;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleScanCariProduk() async {
    final sku = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Cari Produk',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;

    try {
      final product = await context.read<FindBarangBySku>().call(sku);
      if (!mounted) return;
      if (product == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Produk dengan SKU "$sku" tidak ditemukan.')),
        );
        return;
      }
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(product.namaBarang),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SKU: ${product.sku}'),
              if (product.brand.isNotEmpty) Text('Brand: ${product.brand}'),
              if (product.varian.isNotEmpty) Text('Varian: ${product.varian}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mencari SKU: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final auth = context.watch<AuthProvider>();
    final data = provider.data;
    final userName = auth.user?.nama.trim().isNotEmpty == true
        ? auth.user!.nama
        : 'Petugas Gudang';

    final query = _searchQuery.trim().toLowerCase();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Builder(
        builder: (context) {
          if (provider.isLoading && data == null) {
            return const LoadingView(message: 'Memuat ringkasan dashboard...');
          }

          if (provider.errorMessage != null && data == null) {
            return ErrorState(
              message: provider.errorMessage!,
              onRetry: () => context.read<DashboardProvider>().loadDashboard(),
            );
          }

          if (data == null) {
            return EmptyState(
              title: 'Data Dashboard Kosong',
              subtitle: 'Tarik ke bawah untuk memuat ulang ringkasan inventaris.',
              actionLabel: 'Muat Ulang',
              onAction: () => context.read<DashboardProvider>().loadDashboard(),
            );
          }

          final filteredStok = query.isEmpty
              ? data.peringatanStok
              : data.peringatanStok
                  .where((e) =>
                      e.namaBarang.toLowerCase().contains(query) ||
                      e.sku.toLowerCase().contains(query))
                  .toList();

          final filteredEd = query.isEmpty
              ? data.peringatanEd
              : data.peringatanEd
                  .where((e) =>
                      e.namaBarang.toLowerCase().contains(query) ||
                      e.namaKloter.toLowerCase().contains(query))
                  .toList();

          final filteredAktivitas = query.isEmpty
              ? data.aktivitasTerbaru
              : data.aktivitasTerbaru
                  .where((e) =>
                      e.namaBarang.toLowerCase().contains(query) ||
                      e.namaKloter.toLowerCase().contains(query) ||
                      e.namaPetugas.toLowerCase().contains(query))
                  .toList();

          return RefreshIndicator(
            onRefresh: () => context.read<DashboardProvider>().loadDashboard(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 108),
              children: [
                // Header Navy Gradient + Search & Scan Bar
                _DashboardHeader(
                  userName: userName,
                  searchController: _searchController,
                  hasQuery: query.isNotEmpty,
                  onSearchChanged: (val) => setState(() => _searchQuery = val),
                  onClearSearch: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  onScanPressed: _handleScanCariProduk,
                  onProfilePressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    );
                  },
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Statistik Perputaran Barang (1 Bulan)
                      _StatistikPerputaranCard(
                        aktivitas: data.aktivitasTerbaru,
                      ),
                      const SizedBox(height: 20),

                      // Kumpulan Menu Operasional
                      const _SectionHeader(title: 'Menu Operasional'),
                      const SizedBox(height: 10),
                      _QuickMenuGrid(
                        onBarangMasuk: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => BarangMasukPage()),
                          );
                        },
                        onPindahDisplay: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => PergerakanPage()),
                          );
                        },
                        onKurangiStok: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => PenguranganPage()),
                          );
                        },
                        onStockOpname: () => widget.onNavigateTab?.call(4),
                      ),
                      const SizedBox(height: 22),

                      // Peringatan 1: Stok Gudang & Display Menipis
                      _SectionHeader(
                        title: 'Peringatan Stok Gudang & Display Menipis',
                        trailing: StatusBadge(
                          label: '${filteredStok.length} produk',
                          variant: filteredStok.isEmpty
                              ? StatusBadgeVariant.success
                              : StatusBadgeVariant.warning,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (filteredStok.isEmpty)
                        _CompactEmptyCard(
                          message: query.isEmpty
                              ? 'Semua stok produk berada di atas batas minimum.'
                              : 'Tidak ada produk menipis yang cocok dengan "$query".',
                        )
                      else
                        ...filteredStok.take(5).map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _PeringatanStokTile(item: item),
                              ),
                            ),
                      const SizedBox(height: 18),

                      // Peringatan 2: Kloter Mendekati Kedaluwarsa
                      _SectionHeader(
                        title: 'Peringatan Kloter Mendekati Kedaluwarsa',
                        trailing: StatusBadge(
                          label: '${filteredEd.length} kloter',
                          variant: filteredEd.isEmpty
                              ? StatusBadgeVariant.success
                              : StatusBadgeVariant.danger,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (filteredEd.isEmpty)
                        _CompactEmptyCard(
                          message: query.isEmpty
                              ? 'Tidak ada kloter yang mendekati kedaluwarsa (<= 30 hari).'
                              : 'Tidak ada kloter ED yang cocok dengan "$query".',
                        )
                      else
                        ...filteredEd.take(5).map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _PeringatanEdTile(item: item),
                              ),
                            ),
                      const SizedBox(height: 18),

                      // Riwayat Aktivitas
                      _SectionHeader(
                        title: 'Riwayat Aktivitas',
                        trailing: TextButton(
                          onPressed: () {
                            if (widget.onNavigateTab != null) {
                              widget.onNavigateTab!(5);
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => RiwayatPage()),
                              );
                            }
                          },
                          child: const Text('Lihat Semua'),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (filteredAktivitas.isEmpty)
                        _CompactEmptyCard(
                          message: query.isEmpty
                              ? 'Belum ada aktivitas transaksi tercatat.'
                              : 'Tidak ada aktivitas yang cocok dengan "$query".',
                        )
                      else
                        ...filteredAktivitas.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _AktivitasTile(item: item),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.userName,
    required this.searchController,
    required this.hasQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onScanPressed,
    required this.onProfilePressed,
  });

  final String userName;
  final TextEditingController searchController;
  final bool hasQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onScanPressed;
  final VoidCallback onProfilePressed;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onProfilePressed,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi,',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$userName!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Profil & Pengaturan',
                onPressed: onProfilePressed,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Cari Produk Anda',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Ketik nama produk atau SKU...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (hasQuery)
                  IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: onClearSearch,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: onScanPressed,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMenuGrid extends StatelessWidget {
  const _QuickMenuGrid({
    required this.onBarangMasuk,
    required this.onPindahDisplay,
    required this.onKurangiStok,
    required this.onStockOpname,
  });

  final VoidCallback onBarangMasuk;
  final VoidCallback onPindahDisplay;
  final VoidCallback onKurangiStok;
  final VoidCallback onStockOpname;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.35,
      children: [
        _QuickMenuCard(
          icon: Icons.add_box_rounded,
          label: 'Barang Masuk Gudang',
          iconColor: AppColors.successText,
          bgColor: AppColors.successBg,
          onTap: onBarangMasuk,
        ),
        _QuickMenuCard(
          icon: Icons.move_down_rounded,
          label: 'Pindah Gudang ke Display',
          iconColor: AppColors.primary,
          bgColor: AppColors.primarySoft,
          onTap: onPindahDisplay,
        ),
        _QuickMenuCard(
          icon: Icons.remove_shopping_cart_rounded,
          label: 'Pengurangan Stok',
          iconColor: AppColors.warningText,
          bgColor: AppColors.warningBg,
          onTap: onKurangiStok,
        ),
        _QuickMenuCard(
          icon: Icons.fact_check_rounded,
          label: 'Stok Opname',
          iconColor: AppColors.infoText,
          bgColor: AppColors.infoBg,
          onTap: onStockOpname,
        ),
      ],
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatistikPerputaranCard extends StatelessWidget {
  const _StatistikPerputaranCard({required this.aktivitas});

  final List<AktivitasItem> aktivitas;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final oneMonthAgo = now.subtract(const Duration(days: 30));

    final monthlyItems = aktivitas.where((item) {
      final jenis = item.jenis.toLowerCase();
      final isTrackedType = jenis == 'masuk' ||
          jenis == 'pergerakan' ||
          jenis == 'terjual' ||
          jenis == 'return';
      return isTrackedType && !item.tanggal.isBefore(oneMonthAgo);
    }).toList();

    final uniqueSkus = monthlyItems.map((e) => e.namaBarang).toSet().length;

    // Kelompokkan per tanggal (dd/MM)
    final Map<String, _DailyTurnover> byDate = {};
    for (final item in monthlyItems) {
      final d = item.tanggal;
      final key =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
      final entry = byDate.putIfAbsent(
        key,
        () => _DailyTurnover(date: DateTime(d.year, d.month, d.day), label: key),
      );
      final jenis = item.jenis.toLowerCase();
      if (jenis == 'masuk') {
        entry.masuk += item.jumlah;
      } else if (jenis == 'pergerakan') {
        entry.pindah += item.jumlah;
      } else {
        entry.keluar += item.jumlah;
      }
    }

    final sortedDays = byDate.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final displayDays = sortedDays.length > 7
        ? sortedDays.sublist(sortedDays.length - 7)
        : sortedDays;

    int maxTotal = 1;
    for (final day in displayDays) {
      if (day.total > maxTotal) maxTotal = day.total;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Statistik Perputaran Barang',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$uniqueSkus SKU bertransaksi (30 hari)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '1 Bulan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (displayDays.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Belum ada aktivitas perputaran barang dalam 1 bulan terakhir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                ),
              )
            else
              SizedBox(
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: displayDays.map((day) {
                    const maxBarHeight = 92.0;
                    final masukH = (day.masuk / maxTotal) * maxBarHeight;
                    final pindahH = (day.pindah / maxTotal) * maxBarHeight;
                    final keluarH = (day.keluar / maxTotal) * maxBarHeight;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${day.total}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 22,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (keluarH > 0)
                                      Container(
                                        height: keluarH.clamp(4.0, maxBarHeight),
                                        color: AppColors.lavender,
                                      ),
                                    if (pindahH > 0)
                                      Container(
                                        height: pindahH.clamp(4.0, maxBarHeight),
                                        color: AppColors.primaryLight,
                                      ),
                                    if (masukH > 0)
                                      Container(
                                        height: masukH.clamp(4.0, maxBarHeight),
                                        color: AppColors.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              day.label,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ChartLegend(color: AppColors.primary, label: 'Masuk'),
                _ChartLegend(color: AppColors.primaryLight, label: 'Pindah Display'),
                _ChartLegend(color: AppColors.lavender, label: 'Pengurangan'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyTurnover {
  _DailyTurnover({required this.date, required this.label});

  final DateTime date;
  final String label;
  int masuk = 0;
  int pindah = 0;
  int keluar = 0;

  int get total => masuk + pindah + keluar;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _CompactEmptyCard extends StatelessWidget {
  const _CompactEmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          message,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _PeringatanStokTile extends StatelessWidget {
  const _PeringatanStokTile({required this.item});

  final PeringatanStok item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        dense: true,
        title: Text(
          item.namaBarang,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        subtitle: Text(
          'SKU: ${item.sku} • Gudang ${item.totalGudang} | Display ${item.totalDisplay}',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: StatusBadge.fromStokStatus(item.statusStok),
      ),
    );
  }
}

class _PeringatanEdTile extends StatelessWidget {
  const _PeringatanEdTile({required this.item});

  final PeringatanEd item;

  @override
  Widget build(BuildContext context) {
    final sisa = AppFormatters.sisaHari(item.tanggalKedaluwarsa);
    final isExpired = sisa <= 0;

    return Card(
      child: ListTile(
        dense: true,
        title: Text(
          '${item.namaBarang} (${item.namaKloter})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        subtitle: Text(
          'ED: ${AppFormatters.formatTanggal(item.tanggalKedaluwarsa)} • Sisa stok: ${item.totalStok} pcs',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: StatusBadge(
          label: isExpired ? 'Kedaluwarsa' : '$sisa hari lagi',
          variant: isExpired
              ? StatusBadgeVariant.danger
              : StatusBadgeVariant.warning,
        ),
      ),
    );
  }
}

class _AktivitasTile extends StatelessWidget {
  const _AktivitasTile({required this.item});

  final AktivitasItem item;

  @override
  Widget build(BuildContext context) {
    final (label, variant) = switch (item.jenis.toLowerCase()) {
      'masuk' => ('Masuk', StatusBadgeVariant.success),
      'pergerakan' => ('Pindah', StatusBadgeVariant.purple),
      'terjual' => ('Terjual', StatusBadgeVariant.info),
      'return' => ('Return', StatusBadgeVariant.warning),
      'opname' => ('Opname', StatusBadgeVariant.neutral),
      _ => (item.jenis, StatusBadgeVariant.neutral),
    };

    return Card(
      child: ListTile(
        dense: true,
        leading: StatusBadge(label: label, variant: variant),
        title: Text(
          '${item.namaBarang} (${item.namaKloter})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        subtitle: Text(
          '${item.lokasi} • ${AppFormatters.formatTanggal(item.tanggal)} • ${item.namaPetugas}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
        trailing: Text(
          '${item.jumlah} pcs',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
