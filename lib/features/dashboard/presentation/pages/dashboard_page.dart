import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../auth/presentation/pages/profile_page.dart';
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
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/dashboard_summary_grid.dart';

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().loadDashboard();
    });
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
    final data = provider.data;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SIGKP Mobile'),
            Text(
              'Inventaris Gudang Kosmetik',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profil & Logout',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primarySoft,
              child: Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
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

          return RefreshIndicator(
            onRefresh: () => context.read<DashboardProvider>().loadDashboard(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DashboardSummaryGrid(summary: data.summary),
                const SizedBox(height: 20),
                const _SectionHeader(title: 'Aksi Cepat'),
                const SizedBox(height: 10),
                DashboardQuickActions(
                  onScanProduct: _handleScanCariProduk,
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
                  onStockOpname: () => widget.onNavigateTab?.call(3),
                ),
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Peringatan Stok Kritis',
                  trailing: StatusBadge(
                    label: '${data.peringatanStok.length} produk',
                    variant: data.peringatanStok.isEmpty
                        ? StatusBadgeVariant.success
                        : StatusBadgeVariant.warning,
                  ),
                ),
                const SizedBox(height: 10),
                if (data.peringatanStok.isEmpty)
                  const _CompactEmptyCard(
                    message: 'Semua stok produk berada di atas batas minimum.',
                  )
                else
                  ...data.peringatanStok.take(5).map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _PeringatanStokTile(item: item),
                        ),
                      ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: 'Kloter Mendekati Kedaluwarsa',
                  trailing: StatusBadge(
                    label: '${data.peringatanEd.length} kloter',
                    variant: data.peringatanEd.isEmpty
                        ? StatusBadgeVariant.success
                        : StatusBadgeVariant.danger,
                  ),
                ),
                const SizedBox(height: 10),
                if (data.peringatanEd.isEmpty)
                  const _CompactEmptyCard(
                    message: 'Tidak ada kloter yang mendekati kedaluwarsa (<= 30 hari).',
                  )
                else
                  ...data.peringatanEd.take(5).map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _PeringatanEdTile(item: item),
                        ),
                      ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: 'Aktivitas Terbaru',
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => RiwayatPage()),
                      );
                    },
                    child: const Text('Lihat Semua'),
                  ),
                ),
                const SizedBox(height: 6),
                if (data.aktivitasTerbaru.isEmpty)
                  const _CompactEmptyCard(
                    message: 'Belum ada aktivitas transaksi tercatat.',
                  )
                else
                  ...data.aktivitasTerbaru.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AktivitasTile(item: item),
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
