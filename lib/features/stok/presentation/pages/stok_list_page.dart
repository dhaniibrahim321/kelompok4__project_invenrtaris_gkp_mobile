import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/stok_produk.dart';
import '../providers/stok_provider.dart';
import '../widgets/stok_produk_card.dart';
import '../widgets/stok_summary_header.dart';
import 'stok_detail_page.dart';

class StokListPage extends StatefulWidget {
  const StokListPage({super.key});

  @override
  State<StokListPage> createState() => _StokListPageState();
}

class _StokListPageState extends State<StokListPage> {
  final TextEditingController _searchController = TextEditingController();

  static const _statusFilters = <(String, String)>[
    ('semua', 'Semua'),
    ('tersedia', 'Tersedia'),
    ('menipis', 'Menipis'),
    ('habis', 'Habis'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StokProvider>().loadStok();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetail(StokProduk produk) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StokDetailPage(produk: produk),
      ),
    );
    if (!mounted) return;
    context.read<StokProvider>().loadStok();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StokProvider>();
    final items = provider.filteredProduk;

    return Scaffold(
      appBar: AppBar(title: Text('Stok Barang')),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.allProduk.isEmpty) {
            return LoadingView(message: 'Memuat data stok barang...');
          }

          if (provider.errorMessage != null && provider.allProduk.isEmpty) {
            return ErrorState(
              message: provider.errorMessage!,
              onRetry: () => context.read<StokProvider>().loadStok(),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<StokProvider>().loadStok(),
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                StokSummaryHeader(
                  totalProduk: provider.totalProdukAktif,
                  totalGudang: provider.totalStokGudang,
                  totalDisplay: provider.totalStokDisplay,
                ),
                SizedBox(height: 14),
                SearchWithScanBar(
                  controller: _searchController,
                  hintText: 'Cari nama produk, brand, atau SKU...',
                  scannerTitle: 'Scan Barcode Stok',
                  onChanged: provider.setSearchQuery,
                  onScanResult: (sku) {
                    provider.setSearchQuery(sku);
                    final matches = provider.filteredProduk;
                    if (matches.length == 1) {
                      _openDetail(matches.first);
                    }
                  },
                ),
                SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusFilters.length,
                    separatorBuilder: (_, _) => SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final (key, label) = _statusFilters[index];
                      final isSelected = provider.selectedStatus == key;
                      final count = provider.countByStatus(key);
                      return FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        label: Text('$label ($count)'),
                        onSelected: (_) => provider.setSelectedStatus(key),
                        selectedColor: AppColors.primarySoft,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: provider.allProduk.isEmpty
                          ? 'Belum Ada Data Stok'
                          : 'Produk Tidak Ditemukan',
                      subtitle: provider.allProduk.isEmpty
                          ? 'Tambahkan master produk dan catat barang masuk untuk melihat stok.'
                          : 'Ubah kata kunci pencarian atau pilih filter status lainnya.',
                    ),
                  )
                else
                  ...items.map(
                    (produk) => Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: StokProdukCard(
                        produk: produk,
                        onTap: () => _openDetail(produk),
                      ),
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
