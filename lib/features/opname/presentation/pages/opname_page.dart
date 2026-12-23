import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../barang/domain/entities/barang.dart';
import '../../../barang/presentation/providers/barang_provider.dart';
import '../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../domain/entities/opname_kloter_option.dart';
import '../../domain/entities/simpan_opname_params.dart';
import '../providers/opname_provider.dart';

class OpnamePage extends StatefulWidget {
  const OpnamePage({super.key});

  @override
  State<OpnamePage> createState() => _OpnamePageState();
}

class _OpnamePageState extends State<OpnamePage> {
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
      context.read<OpnameProvider>().loadKloterOptions();
      final barangProv = context.read<BarangProvider>();
      if (barangProv.items.isEmpty) {
        barangProv.loadBarangList();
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
      title: 'Scan Barcode Opname',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;
    _searchController.text = sku.trim();
    setState(() => _searchQuery = sku.trim());
  }

  Future<void> _downloadCsv(
    List<MapEntry<int, List<OpnameKloterOption>>> products,
    Map<int, Barang> barangById,
  ) async {
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk diunduh.')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('Tanggal,SKU,Nama Produk,Brand,Varian,Stok Gudang,Stok Display,Total Stok');
    final tanggal = AppFormatters.formatTanggal(DateTime.now());

    String escapeCsv(String v) => '"${v.replaceAll('"', '""')}"';

    for (final entry in products) {
      final kloters = entry.value;
      final first = kloters.first;
      final meta = barangById[entry.key];
      final totalGudang = kloters.fold<int>(0, (s, k) => s + k.stokGudang);
      final totalDisplay = kloters.fold<int>(0, (s, k) => s + k.stokDisplay);
      final total = totalGudang + totalDisplay;

      buffer.writeln(
        [
          escapeCsv(tanggal),
          escapeCsv(first.sku),
          escapeCsv(first.namaBarang),
          escapeCsv(meta?.brand ?? ''),
          escapeCsv(meta?.varian ?? ''),
          totalGudang,
          totalDisplay,
          total,
        ].join(','),
      );
    }

    final csvContent = buffer.toString();
    final filterTag = _brandQuery.trim().isEmpty
        ? 'semua'
        : _brandQuery.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final fileName =
        'stok_opname_${filterTag}_${DateTime.now().millisecondsSinceEpoch}.csv';

    try {
      final file = File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName');
      await file.writeAsString(csvContent);
      await Clipboard.setData(ClipboardData(text: csvContent));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'CSV tersimpan ($fileName) & disalin ke clipboard.',
          ),
        ),
      );
    } catch (e) {
      await Clipboard.setData(ClipboardData(text: csvContent));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data CSV berhasil disalin ke clipboard.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final opnameProv = context.watch<OpnameProvider>();
    final barangProv = context.watch<BarangProvider>();

    // Map idBarang -> Barang metadata (brand, varian, fotoUrl)
    final Map<int, Barang> barangById = {
      for (final b in barangProv.items) b.id: b,
    };

    // Group kloterOptions by idBarang
    final Map<int, List<OpnameKloterOption>> groupedByProduct = {};
    for (final k in opnameProv.kloterOptions) {
      groupedByProduct.putIfAbsent(k.idBarang, () => []).add(k);
    }

    final brandQuery = _brandQuery.trim().toLowerCase();
    final query = _searchQuery.trim().toLowerCase();
    final filteredProducts = groupedByProduct.entries.where((entry) {
      final kloters = entry.value;
      final first = kloters.first;
      final meta = barangById[entry.key];
      final brand = meta?.brand.trim() ?? '';

      if (brandQuery.isNotEmpty &&
          !brand.toLowerCase().contains(brandQuery)) {
        return false;
      }

      if (query.isNotEmpty) {
        final matchName = first.namaBarang.toLowerCase().contains(query);
        final matchSku = first.sku.toLowerCase().contains(query);
        final matchBrand = brand.toLowerCase().contains(query);
        if (!matchName && !matchSku && !matchBrand) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Opname'),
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
        actions: [
          IconButton(
            tooltip: 'Download CSV Stok Opname',
            onPressed: () => _downloadCsv(filteredProducts, barangById),
            icon: const Icon(Icons.download_rounded, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header ungu flat dengan Tanggal & 2 Filter (Brand + SKU/Nama + Scan)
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
              firstChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Tanggal: ${AppFormatters.formatTanggal(DateTime.now())}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Filter 1: Brand (ketik bebas)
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
                                onChanged: (v) =>
                                    setState(() => _brandQuery = v),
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
                    // Filter 2: SKU / Nama Produk + Scan Barcode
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
                                onChanged: (v) =>
                                    setState(() => _searchQuery = v),
                                style: const TextStyle(fontSize: 13),
                                decoration: const InputDecoration(
                                  hintText: 'SKU / nama produk',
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
              ],
            ),
            ),
          ),

          // Daftar Produk untuk Stok Opname
          Expanded(
            child: Builder(
              builder: (context) {
                if (opnameProv.isLoadingOptions &&
                    opnameProv.kloterOptions.isEmpty) {
                  return const LoadingView(
                    message: 'Memuat data produk & kloter...',
                  );
                }

                if (opnameProv.errorMessage != null &&
                    opnameProv.kloterOptions.isEmpty) {
                  return ErrorState(
                    message: opnameProv.errorMessage!,
                    onRetry: () => opnameProv.loadKloterOptions(),
                  );
                }

                if (filteredProducts.isEmpty) {
                  return EmptyState(
                    title: 'Produk Tidak Ditemukan',
                    subtitle: query.isEmpty && brandQuery.isEmpty
                        ? 'Belum ada kloter aktif untuk dilakukan stok opname.'
                        : 'Tidak ada produk yang cocok dengan filter saat ini.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => opnameProv.loadKloterOptions(),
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
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final entry = filteredProducts[index];
                      return _OpnameProductCard(
                        key: ValueKey<int>(entry.key),
                        kloters: entry.value,
                        barangMeta: barangById[entry.key],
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

class _OpnameProductCard extends StatefulWidget {
  const _OpnameProductCard({
    super.key,
    required this.kloters,
    this.barangMeta,
  });

  final List<OpnameKloterOption> kloters;
  final Barang? barangMeta;

  @override
  State<_OpnameProductCard> createState() => _OpnameProductCardState();
}

class _OpnameProductCardState extends State<_OpnameProductCard> {
  late TextEditingController _fisikController;
  late int _selectedKloterId;
  String _selectedLokasi = 'gudang';
  bool _isSaving = false;

  int get _totalGudang =>
      widget.kloters.fold(0, (sum, k) => sum + k.stokGudang);
  int get _totalDisplay =>
      widget.kloters.fold(0, (sum, k) => sum + k.stokDisplay);
  int get _totalSistem => _totalGudang + _totalDisplay;

  @override
  void initState() {
    super.initState();
    _selectedKloterId = widget.kloters.first.idKloter;
    _fisikController = TextEditingController(text: '$_totalSistem');
  }

  @override
  void didUpdateWidget(covariant _OpnameProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.kloters.any((k) => k.idKloter == _selectedKloterId)) {
      _selectedKloterId = widget.kloters.first.idKloter;
    }
  }

  @override
  void dispose() {
    _fisikController.dispose();
    super.dispose();
  }

  Future<void> _simpanOpname() async {
    final fisikTotal = int.tryParse(_fisikController.text.trim());
    if (fisikTotal == null || fisikTotal < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jumlah stok fisik yang valid.')),
      );
      return;
    }

    final selisih = fisikTotal - _totalSistem;
    final selectedKloter = widget.kloters.firstWhere(
      (k) => k.idKloter == _selectedKloterId,
      orElse: () => widget.kloters.first,
    );

    final stokLokasiSekarang = selectedKloter.stokByLokasi(_selectedLokasi);
    final stokFisikLokasiBaru = stokLokasiSekarang + selisih;

    if (stokFisikLokasiBaru < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok $_selectedLokasi di ${selectedKloter.namaKloter} ($stokLokasiSekarang) tidak cukup untuk pengurangan ${selisih.abs()}.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final ok = await context.read<OpnameProvider>().submitOpname(
          SimpanOpnameParams(
            idKloter: selectedKloter.idKloter,
            lokasi: _selectedLokasi,
            stokFisik: stokFisikLokasiBaru,
            tanggalOpname: DateTime.now(),
            terapkanKeStok: true,
            catatan: selisih == 0
                ? 'Sesuai (Total sistem $_totalSistem)'
                : 'Penyesuaian ${selisih > 0 ? '+$selisih' : selisih} dari total $_totalSistem ke $fisikTotal',
          ),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stok opname ${selectedKloter.namaBarang} berhasil disimpan.',
          ),
        ),
      );
      await context.read<OpnameProvider>().loadKloterOptions();
    } else {
      final err = context.read<OpnameProvider>().errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Gagal menyimpan stok opname.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.kloters.first;
    final brand = widget.barangMeta?.brand ?? '';
    final varian = widget.barangMeta?.varian ?? '';
    final fotoUrl = widget.barangMeta?.fotoUrl;

    final fisikInput = int.tryParse(_fisikController.text.trim()) ?? _totalSistem;
    final selisih = fisikInput - _totalSistem;
    final isSesuai = selisih == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Info Produk + Total/Gudang/Display
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Produk
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFE2E8F0),
                    child: fotoUrl != null && fotoUrl.isNotEmpty
                        ? Image.network(
                            fotoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                // Nama, Brand/Varian, SKU
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        first.namaBarang,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (brand.isNotEmpty || varian.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            [brand, varian]
                                .where((e) => e.isNotEmpty)
                                .join(' • '),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'SKU: ${first.sku}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Gudang, Display, Total (minimalis seperti Transaksi)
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
                    'Gudang: $_totalGudang',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Display: $_totalDisplay',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Total: $_totalSistem ${widget.barangMeta?.satuan ?? 'pcs'}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Stok Fisik & Keterangan
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stok Fisik',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _fisikController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keterangan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: isSesuai
                              ? AppColors.successBg
                              : AppColors.warningBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selisih > 0 ? '+$selisih' : '$selisih',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isSesuai
                                    ? AppColors.successText
                                    : AppColors.warningText,
                              ),
                            ),
                            Text(
                              isSesuai ? 'Sesuai' : 'Selisih',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSesuai
                                    ? AppColors.successText
                                    : AppColors.warningText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pilih Kloter & Gudang / Display
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedKloterId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Pilih Kloter',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: widget.kloters
                        .map(
                          (k) => DropdownMenuItem<int>(
                            value: k.idKloter,
                            child: Text(
                              '${k.namaKloter} (G:${k.stokGudang} D:${k.stokDisplay})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedKloterId = val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedLokasi,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Lokasi',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'gudang',
                        child: Text('Gudang', style: TextStyle(fontSize: 12.5)),
                      ),
                      DropdownMenuItem(
                        value: 'display',
                        child:
                            Text('Display', style: TextStyle(fontSize: 12.5)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedLokasi = val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tombol Simpan
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _simpanOpname,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded, size: 18),
                label: Text(_isSaving ? 'Menyimpan...' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
