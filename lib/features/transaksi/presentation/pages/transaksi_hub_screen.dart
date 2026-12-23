import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../../stok/domain/entities/stok_produk.dart';
import '../../../stok/presentation/providers/stok_provider.dart';
import '../../barang_masuk/domain/entities/barang_masuk_produk.dart';
import '../../barang_masuk/presentation/pages/barang_masuk_page.dart';
import '../../pengurangan/domain/entities/pengurangan_produk.dart';
import '../../pengurangan/presentation/pages/pengurangan_page.dart';
import '../../pergerakan/domain/entities/pergerakan_produk.dart';
import '../../pergerakan/presentation/pages/pergerakan_page.dart';

class TransaksiHubScreen extends StatefulWidget {
  const TransaksiHubScreen({super.key});

  @override
  State<TransaksiHubScreen> createState() => _TransaksiHubScreenState();
}

class _TransaksiHubScreenState extends State<TransaksiHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  String _brandQuery = '';
  String _searchQuery = '';
  bool _isCollapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stokProv = context.read<StokProvider>();
      if (stokProv.allProduk.isEmpty) {
        stokProv.loadStok();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _brandController.dispose();
    super.dispose();
  }

  Future<void> _handleScanBarcode() async {
    final sku = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Produk Transaksi',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;
    _searchController.text = sku.trim();
    setState(() => _searchQuery = sku.trim());
  }

  Future<void> _openBarangMasuk(StokProduk produk) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BarangMasukPage(
          initialProduk: BarangMasukProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
        ),
      ),
    );
    if (!mounted) return;
    await context.read<StokProvider>().loadStok();
  }

  Future<void> _openPergerakan(StokProduk produk) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PergerakanPage(
          initialProduk: PergerakanProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
        ),
      ),
    );
    if (!mounted) return;
    await context.read<StokProvider>().loadStok();
  }

  Future<void> _openPengurangan(StokProduk produk) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PenguranganPage(
          initialProduk: PenguranganProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
        ),
      ),
    );
    if (!mounted) return;
    await context.read<StokProvider>().loadStok();
  }

  @override
  Widget build(BuildContext context) {
    final stokProv = context.watch<StokProvider>();

    final brandQuery = _brandQuery.trim().toLowerCase();
    final query = _searchQuery.trim().toLowerCase();
    final filtered = stokProv.allProduk.where((p) {
      if (brandQuery.isNotEmpty &&
          !p.brand.trim().toLowerCase().contains(brandQuery)) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchName = p.namaBarang.toLowerCase().contains(query);
        final matchSku = p.sku.toLowerCase().contains(query);
        final matchBrand = p.brand.toLowerCase().contains(query);
        if (!matchName && !matchSku && !matchBrand) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Stok'),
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
          // Header Filter Brand + SKU/Nama + Scan Barcode
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 240),
              firstCurve: Curves.easeInOutCubic,
              secondCurve: Curves.easeInOutCubic,
              sizeCurve: Curves.easeInOutCubic,
              crossFadeState: _isCollapsed
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              secondChild: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    () {
                      final parts = <String>[];
                      if (_brandQuery.trim().isNotEmpty) {
                        parts.add('Brand: ${_brandQuery.trim()}');
                      }
                      if (_searchQuery.trim().isNotEmpty) {
                        parts.add('"${_searchQuery.trim()}"');
                      }
                      return parts.isEmpty
                          ? 'Filter: Semua Produk'
                          : 'Filter: ${parts.join(' • ')}';
                    }(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              firstChild: Row(
              children: [
                // Filter Brand (ketik bebas)
                Expanded(
                  flex: 4,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _brandController,
                            onChanged: (v) => setState(() => _brandQuery = v),
                            style: const TextStyle(fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'Brand...',
                              hintStyle: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_brandQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _brandController.clear();
                              setState(() => _brandQuery = '');
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Search SKU / Nama + Scan
                Expanded(
                  flex: 6,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: const TextStyle(fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'SKU / nama barang',
                              hintStyle: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Scan Barcode',
                  onPressed: _handleScanBarcode,
                  icon: const Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            ),
          ),

          // Daftar Produk untuk Transaksi
          Expanded(
            child: Builder(
              builder: (context) {
                if (stokProv.isLoading && stokProv.allProduk.isEmpty) {
                  return const LoadingView(message: 'Memuat daftar produk...');
                }

                if (stokProv.errorMessage != null && stokProv.allProduk.isEmpty) {
                  return ErrorState(
                    message: stokProv.errorMessage!,
                    onRetry: () => stokProv.loadStok(),
                  );
                }

                if (filtered.isEmpty) {
                  return EmptyState(
                    title: 'Produk Tidak Ditemukan',
                    subtitle: query.isEmpty && brandQuery.isEmpty
                        ? 'Belum ada data produk yang tersedia.'
                        : 'Tidak ada produk yang cocok dengan filter saat ini.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => stokProv.loadStok(),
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
                    child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final produk = filtered[index];
                      return _TransaksiProdukCard(
                        produk: produk,
                        onBarangMasuk: () => _openBarangMasuk(produk),
                        onPindahDisplay: () => _openPergerakan(produk),
                        onKurangiStok: () => _openPengurangan(produk),
                      );
                    },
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

class _TransaksiProdukCard extends StatelessWidget {
  const _TransaksiProdukCard({
    required this.produk,
    required this.onBarangMasuk,
    required this.onPindahDisplay,
    required this.onKurangiStok,
  });

  final StokProduk produk;
  final VoidCallback onBarangMasuk;
  final VoidCallback onPindahDisplay;
  final VoidCallback onKurangiStok;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 48,
                    height: 48,
                    color: const Color(0xFFE2E8F0),
                    child: produk.fotoUrl != null && produk.fotoUrl!.isNotEmpty
                        ? Image.network(
                            produk.fotoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produk.namaBarang,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [produk.brand, produk.varian, 'SKU: ${produk.sku}']
                            .where((e) => e.trim().isNotEmpty)
                            .join(' • '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge.fromStokStatus(produk.statusStok),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Gudang: ${produk.totalGudang}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Display: ${produk.totalDisplay}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Total: ${produk.totalStok} ${produk.satuan}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onBarangMasuk,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.add_box_outlined, size: 15),
                    label: const Text(
                      'Masuk',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPindahDisplay,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.move_down_rounded, size: 15),
                    label: const Text(
                      'Pindah',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onKurangiStok,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warningBg,
                      foregroundColor: AppColors.warningText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(
                      Icons.remove_shopping_cart_outlined,
                      size: 15,
                    ),
                    label: const Text(
                      'Kurangi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5),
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
