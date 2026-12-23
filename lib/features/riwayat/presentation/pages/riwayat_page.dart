import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../providers/riwayat_provider.dart';
import '../widgets/riwayat_aktivitas_card.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isCollapsed = false;

  static const _jenisFilters = <(String, String)>[
    ('semua', 'Semua'),
    ('masuk', 'Barang Masuk'),
    ('pergerakan', 'Pindah Display'),
    ('terjual', 'Terjual'),
    ('return', 'Return'),
    ('opname', 'Stock Opname'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RiwayatProvider>().loadRiwayat();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 280), () {
      if (!mounted) return;
      context.read<RiwayatProvider>().setSearchQuery(value);
    });
  }

  Future<void> _pickDateRange() async {
    final provider = context.read<RiwayatProvider>();
    final today = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(today.year, today.month, today.day),
      initialDateRange: provider.dateRange,
      saveText: 'Terapkan',
      helpText: 'Pilih Rentang Tanggal',
    );
    if (picked == null || !mounted) return;
    await provider.setDateRange(picked);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiwayatProvider>();
    final dateRange = provider.dateRange;
    final hasActiveFilter =
        provider.selectedJenis != 'semua' ||
        provider.searchQuery.trim().isNotEmpty ||
        dateRange != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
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
          if (hasActiveFilter)
            TextButton(
              onPressed: () {
                _searchController.clear();
                provider.resetFilters();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Reset'),
            ),
        ],
      ),
      body: Column(
        children: [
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
                      final label = _jenisFilters
                          .firstWhere(
                            (e) => e.$1 == provider.selectedJenis,
                            orElse: () => ('semua', 'Semua'),
                          )
                          .$2;
                      final parts = <String>[label];
                      if (provider.searchQuery.trim().isNotEmpty) {
                        parts.add('"${provider.searchQuery.trim()}"');
                      }
                      if (dateRange != null) {
                        parts.add(
                          '${AppFormatters.formatTanggal(dateRange.start)} - ${AppFormatters.formatTanggal(dateRange.end)}',
                        );
                      }
                      return 'Filter: ${parts.join(' • ')}';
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
                SearchWithScanBar(
                  controller: _searchController,
                  hintText: 'Cari nama barang, SKU, kloter, petugas...',
                  scannerTitle: 'Scan Cari Riwayat',
                  onChanged: _onSearchChanged,
                  onScanResult: (sku) => provider.setSearchQuery(sku),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _jenisFilters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                      final (key, label) = _jenisFilters[index];
                      final isSelected = provider.selectedJenis == key;
                      return FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        label: Text(label),
                        onSelected: (_) => provider.setJenis(key),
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDateRange,
                        icon: const Icon(Icons.date_range_outlined, size: 17),
                        label: Text(
                          dateRange == null
                              ? 'Filter Rentang Tanggal'
                              : '${AppFormatters.formatTanggal(dateRange.start)} - ${AppFormatters.formatTanggal(dateRange.end)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          alignment: Alignment.centerLeft,
                          backgroundColor: Colors.white,
                          foregroundColor: dateRange == null
                              ? AppColors.textPrimary
                              : AppColors.primary,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    if (dateRange != null) ...[
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Hapus rentang tanggal',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        onPressed: () => provider.setDateRange(null),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && provider.items.isEmpty) {
                  return LoadingView(message: 'Memuat riwayat aktivitas...');
                }

                if (provider.errorMessage != null && provider.items.isEmpty) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: () => context.read<RiwayatProvider>().loadRiwayat(),
                  );
                }

                if (provider.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<RiwayatProvider>().loadRiwayat(),
                    child: ListView(
                      physics: AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 56),
                        EmptyState(
                          icon: Icons.history_toggle_off_rounded,
                          title: hasActiveFilter
                              ? 'Aktivitas Tidak Ditemukan'
                              : 'Belum Ada Riwayat Aktivitas',
                          subtitle: hasActiveFilter
                              ? 'Coba ubah filter jenis, kata kunci, atau rentang tanggal.'
                              : 'Seluruh log barang masuk, pindah display, terjual, return, dan opname akan tampil di sini.',
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<RiwayatProvider>().loadRiwayat(),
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
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                      itemCount: provider.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          RiwayatAktivitasCard(item: provider.items[index]),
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
