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
import '../../../stok/presentation/providers/stok_provider.dart';
import '../../../transaksi/barang_masuk/domain/entities/barang_masuk_produk.dart';
import '../../../transaksi/barang_masuk/presentation/pages/barang_masuk_page.dart';
import '../../../transaksi/pengurangan/domain/entities/pengurangan_produk.dart';
import '../../../transaksi/pengurangan/presentation/pages/pengurangan_page.dart';
import '../../../transaksi/pergerakan/domain/entities/pergerakan_produk.dart';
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
      context.read<StokProvider>().loadStok();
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

          final stokProv = context.watch<StokProvider>();
          final allPeringatanStok = stokProv.allProduk.isNotEmpty
              ? stokProv.allProduk
                  .map(
                    (p) => PeringatanStok(
                      idBarang: p.idBarang,
                      sku: p.sku,
                      namaBarang: p.namaBarang,
                      brand: p.brand,
                      satuan: p.satuan,
                      totalGudang: p.totalGudang,
                      totalDisplay: p.totalDisplay,
                      totalStok: p.totalStok,
                      stokMinimum: p.stokMinimum,
                      statusStok: p.statusStok,
                    ),
                  )
                  .toList()
              : data.peringatanStok;

          final filteredStok = query.isEmpty
              ? allPeringatanStok
              : allPeringatanStok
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
            onRefresh: () async {
              await Future.wait([
                context.read<DashboardProvider>().loadDashboard(),
                context.read<StokProvider>().loadStok(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 108),
              children: [
                // Header Ungu Flat + Search & Scan + Statistik Card
                _DashboardHeader(
                  userName: userName,
                  roleLabel: auth.isAdmin ? 'Admin Gudang' : 'Staf Inventaris',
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
                  statCard: _StatistikPerputaranCard(
                    aktivitas: data.aktivitasTerbaru,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Container Putih Rounded: Menu Operasional (gaya Fitur Aplikasi)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF312E81)
                                  .withValues(alpha: 0.14),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Menu Operasional',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => widget.onNavigateTab?.call(2),
                                  borderRadius: BorderRadius.circular(8),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Lihat semua',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _QuickMenuGrid(
                              onBarangMasuk: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BarangMasukPage(),
                                  ),
                                );
                              },
                              onPindahDisplay: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PergerakanPage(),
                                  ),
                                );
                              },
                              onKurangiStok: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PenguranganPage(),
                                  ),
                                );
                              },
                              onStockOpname: () => widget.onNavigateTab?.call(4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Peringatan 1: Stok Gudang Menipis
                      Builder(
                        builder: (context) {
                          final gudangMenipis = filteredStok
                              .where((e) => e.totalGudang <= e.stokMinimum)
                              .toList();
                          return _DashboardSectionCard(
                            title: 'Peringatan Stok Gudang Menipis',
                            trailing: StatusBadge(
                              label: '${gudangMenipis.length} produk',
                              variant: gudangMenipis.isEmpty
                                  ? StatusBadgeVariant.success
                                  : StatusBadgeVariant.warning,
                            ),
                            child: gudangMenipis.isEmpty
                                ? Text(
                                    query.isEmpty
                                        ? 'Semua stok gudang berada di atas batas minimum.'
                                        : 'Tidak ada stok gudang menipis yang cocok dengan "$query".',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: gudangMenipis
                                          .map(
                                            (item) => Container(
                                              width: 280,
                                              margin: const EdgeInsets.only(
                                                right: 10,
                                              ),
                                              child: _PeringatanStokTile(
                                                item: item,
                                                actionLabel: 'Tambah',
                                                onAction: () {
                                                  final p = stokProv
                                                      .findProdukById(
                                                        item.idBarang,
                                                      );
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          BarangMasukPage(
                                                            initialProduk:
                                                                BarangMasukProduk(
                                                              id: item.idBarang,
                                                              sku: item.sku,
                                                              namaBarang: item
                                                                  .namaBarang,
                                                              brand: item.brand,
                                                              varian:
                                                                  p?.varian ??
                                                                      '',
                                                              satuan:
                                                                  item.satuan,
                                                            ),
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Peringatan 2: Stok Display Menipis
                      Builder(
                        builder: (context) {
                          final displayMenipis = filteredStok
                              .where((e) => e.totalDisplay <= e.stokMinimum)
                              .toList();
                          return _DashboardSectionCard(
                            title: 'Peringatan Stok Display Menipis',
                            trailing: StatusBadge(
                              label: '${displayMenipis.length} produk',
                              variant: displayMenipis.isEmpty
                                  ? StatusBadgeVariant.success
                                  : StatusBadgeVariant.warning,
                            ),
                            child: displayMenipis.isEmpty
                                ? Text(
                                    query.isEmpty
                                        ? 'Semua stok display berada di atas batas minimum.'
                                        : 'Tidak ada stok display menipis yang cocok dengan "$query".',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: displayMenipis
                                          .map(
                                            (item) => Container(
                                              width: 280,
                                              margin: const EdgeInsets.only(
                                                right: 10,
                                              ),
                                              child: _PeringatanStokTile(
                                                item: item,
                                                actionLabel: 'Pindah',
                                                onAction: () {
                                                  final p = stokProv
                                                      .findProdukById(
                                                        item.idBarang,
                                                      );
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          PergerakanPage(
                                                            initialProduk:
                                                                PergerakanProduk(
                                                              id: item.idBarang,
                                                              sku: item.sku,
                                                              namaBarang: item
                                                                  .namaBarang,
                                                              brand: item.brand,
                                                              varian:
                                                                  p?.varian ??
                                                                      '',
                                                              satuan:
                                                                  item.satuan,
                                                            ),
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Peringatan 3: Kloter Mendekati Kedaluwarsa
                      _DashboardSectionCard(
                        title: 'Peringatan Kloter Mendekati Kedaluwarsa',
                        trailing: StatusBadge(
                          label: '${filteredEd.length} kloter',
                          variant: filteredEd.isEmpty
                              ? StatusBadgeVariant.success
                              : StatusBadgeVariant.danger,
                        ),
                        child: filteredEd.isEmpty
                            ? Text(
                                query.isEmpty
                                    ? 'Tidak ada kloter yang mendekati kedaluwarsa (<= 30 hari).'
                                    : 'Tidak ada kloter ED yang cocok dengan "$query".',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: filteredEd
                                      .map(
                                        (item) => Container(
                                          width: 280,
                                          margin: const EdgeInsets.only(
                                            right: 10,
                                          ),
                                          child: _PeringatanEdTile(
                                            item: item,
                                            onAction: () {
                                              final p = stokProv.findProdukById(
                                                item.idBarang,
                                              );
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      PenguranganPage(
                                                        initialProduk:
                                                            PenguranganProduk(
                                                          id: item.idBarang,
                                                          sku: p?.sku ?? '',
                                                          namaBarang:
                                                              item.namaBarang,
                                                          brand: p?.brand ?? '',
                                                          varian:
                                                              p?.varian ?? '',
                                                          satuan:
                                                              p?.satuan ??
                                                                  'pcs',
                                                        ),
                                                        initialKloterId:
                                                            item.idKloter,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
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
    required this.roleLabel,
    required this.searchController,
    required this.hasQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onScanPressed,
    required this.onProfilePressed,
    required this.statCard,
  });

  final String userName;
  final String roleLabel;
  final TextEditingController searchController;
  final bool hasQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onScanPressed;
  final VoidCallback onProfilePressed;
  final Widget statCard;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 12, 16, 18),
      decoration: const BoxDecoration(
        color: AppColors.primary,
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
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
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
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      roleLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onProfilePressed,
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Ketik nama produk atau SKU...',
                      hintStyle: TextStyle(
                        fontSize: 13,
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
                  padding: const EdgeInsets.only(right: 5),
                  child: InkWell(
                    onTap: onScanPressed,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistik Perputaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                AppFormatters.formatTanggal(DateTime.now()),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          statCard,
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.add_box_rounded,
            label: 'Barang\nMasuk',
            iconColor: AppColors.successText,
            bgColor: AppColors.successBg,
            onTap: onBarangMasuk,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.move_down_rounded,
            label: 'Pindah\nDisplay',
            iconColor: AppColors.primary,
            bgColor: AppColors.primarySoft,
            onTap: onPindahDisplay,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.remove_shopping_cart_rounded,
            label: 'Kurangi\nStok',
            iconColor: AppColors.warningText,
            bgColor: AppColors.warningBg,
            onTap: onKurangiStok,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickMenuCard(
            icon: Icons.fact_check_rounded,
            label: 'Stok\nOpname',
            iconColor: AppColors.infoText,
            bgColor: AppColors.infoBg,
            onTap: onStockOpname,
          ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.14),
              ),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
        ],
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

    // Bangun daftar 31 hari terakhir agar tampil 31 gedung
    final today = DateTime(now.year, now.month, now.day);
    final List<_DailyTurnover> displayDays = List.generate(31, (i) {
      final d = today.subtract(Duration(days: 30 - i));
      final key =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
      return byDate[key] ?? _DailyTurnover(date: d, label: key);
    });
    final hasAnyData = sortedDays.isNotEmpty;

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
            if (!hasAnyData)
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
                height: 148,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: displayDays.map((day) {
                      const maxBarHeight = 92.0;
                      final masukH = (day.masuk / maxTotal) * maxBarHeight;
                      final pindahH = (day.pindah / maxTotal) * maxBarHeight;
                      final keluarH = (day.keluar / maxTotal) * maxBarHeight;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              day.total > 0 ? '${day.total}' : '',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 16,
                              child: day.total > 0
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (keluarH > 0)
                                          Container(
                                            height: keluarH.clamp(
                                              4.0,
                                              maxBarHeight,
                                            ),
                                            color: const Color(0xFFF59E0B),
                                          ),
                                        if (pindahH > 0)
                                          Container(
                                            height: pindahH.clamp(
                                              4.0,
                                              maxBarHeight,
                                            ),
                                            color: AppColors.primaryLight,
                                          ),
                                        if (masukH > 0)
                                          Container(
                                            height: masukH.clamp(
                                              4.0,
                                              maxBarHeight,
                                            ),
                                            color: AppColors.primary,
                                          ),
                                      ],
                                    )
                                  : Container(
                                      height: 3,
                                      color: AppColors.border,
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              day.label,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ChartLegend(color: AppColors.primary, label: 'Masuk'),
                _ChartLegend(color: AppColors.primaryLight, label: 'Pindah Display'),
                _ChartLegend(color: Color(0xFFF59E0B), label: 'Pengurangan'),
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

class _DashboardSectionCard extends StatelessWidget {
  const _DashboardSectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: title, trailing: trailing),
          const SizedBox(height: 12),
          child,
        ],
      ),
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
  const _PeringatanStokTile({
    required this.item,
    required this.actionLabel,
    required this.onAction,
  });

  final PeringatanStok item;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final fotoUrl = context
        .watch<StokProvider>()
        .findProdukById(item.idBarang)
        ?.fotoUrl;
    final hasImage = fotoUrl != null && fotoUrl.trim().isNotEmpty;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.namaBarang,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge.fromStokStatus(item.statusStok),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: hasImage
                      ? Image.network(
                          fotoUrl,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 52,
                            height: 52,
                            color: const Color(0xFFE2E8F0),
                          ),
                        )
                      : Container(
                          width: 52,
                          height: 52,
                          color: const Color(0xFFE2E8F0),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Gudang: ${item.totalGudang}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Display: ${item.totalDisplay}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PeringatanEdTile extends StatelessWidget {
  const _PeringatanEdTile({
    required this.item,
    required this.onAction,
  });

  final PeringatanEd item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final sisa = AppFormatters.sisaHari(item.tanggalKedaluwarsa);
    final isExpired = sisa <= 0;
    final fotoUrl = context
        .watch<StokProvider>()
        .findProdukById(item.idBarang)
        ?.fotoUrl;
    final hasImage = fotoUrl != null && fotoUrl.trim().isNotEmpty;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.namaBarang,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: isExpired ? 'Kedaluwarsa' : '$sisa hari lagi',
                  variant: isExpired
                      ? StatusBadgeVariant.danger
                      : StatusBadgeVariant.warning,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: hasImage
                      ? Image.network(
                          fotoUrl,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 52,
                            height: 52,
                            color: const Color(0xFFE2E8F0),
                          ),
                        )
                      : Container(
                          width: 52,
                          height: 52,
                          color: const Color(0xFFE2E8F0),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.namaKloter,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'ED: ${AppFormatters.formatTanggal(item.tanggalKedaluwarsa)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Total: ${item.totalStok} pcs',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warningText,
                    side: const BorderSide(color: AppColors.warningText),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Kurangi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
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
