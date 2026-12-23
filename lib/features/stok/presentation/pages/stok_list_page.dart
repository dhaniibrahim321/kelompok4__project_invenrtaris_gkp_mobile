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
  final ScrollController _scrollController = ScrollController();
  bool _isCollapsed = false;

  static const _statusFilters = <(String, String)>[
    ('semua', 'Semua'),
    ('tersedia', 'Tersedia'),
    ('menipis', 'Menipis'),
    ('habis', 'Habis'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StokProvider>().loadStok();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldCollapse = _scrollController.offset > 16;
    if (shouldCollapse != _isCollapsed) {
      setState(() => _isCollapsed = shouldCollapse);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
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
      appBar: AppBar(
        title: const Text('Stok Barang'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StokSummaryHeader(
                  totalProduk: provider.totalProdukAktif,
                  totalGudang: provider.totalStokGudang,
                  totalDisplay: provider.totalStokDisplay,
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 240),
                  firstCurve: Curves.easeInOutCubic,
                  secondCurve: Curves.easeInOutCubic,
                  sizeCurve: Curves.easeInOutCubic,
                  crossFadeState: _isCollapsed
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  secondChild: const SizedBox(width: double.infinity),
                  firstChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 10),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _statusFilters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 6),
                            itemBuilder: (context, index) {
                              final (key, label) = _statusFilters[index];
                              final isSelected = provider.selectedStatus == key;
                              final count = provider.countByStatus(key);
                              return FilterChip(
                                selected: isSelected,
                                showCheckmark: false,
                                label: Text('$label ($count)'),
                                onSelected: (_) =>
                                    provider.setSelectedStatus(key),
                                selectedColor: AppColors.primarySoft,
                                backgroundColor: Colors.white,
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && provider.allProduk.isEmpty) {
                  return LoadingView(message: 'Memuat data stok barang...');
                }

                if (provider.errorMessage != null &&
                    provider.allProduk.isEmpty) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: () => context.read<StokProvider>().loadStok(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<StokProvider>().loadStok(),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.vertical) {
                        final shouldCollapse = notification.metrics.pixels > 16;
                        if (shouldCollapse != _isCollapsed) {
                          setState(() => _isCollapsed = shouldCollapse);
                        }
                      }
                      return false;
                    },
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                    children: [
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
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
                            padding: const EdgeInsets.only(bottom: 10),
                            child: StokProdukCard(
                              produk: produk,
                              onTap: () => _openDetail(produk),
                            ),
                          ),
                        ),
                    ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
