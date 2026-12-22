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
        title: Text('Riwayat Aktivitas'),
        actions: [
          if (hasActiveFilter)
            TextButton(
              onPressed: () {
                _searchController.clear();
                provider.resetFilters();
              },
              child: Text('Reset'),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchWithScanBar(
                  controller: _searchController,
                  hintText: 'Cari nama barang, SKU, kloter, petugas...',
                  scannerTitle: 'Scan Cari Riwayat',
                  onChanged: _onSearchChanged,
                  onScanResult: (sku) => provider.setSearchQuery(sku),
                ),
                SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _jenisFilters.length,
                    separatorBuilder: (_, _) => SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final (key, label) = _jenisFilters[index];
                      final isSelected = provider.selectedJenis == key;
                      return FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        label: Text(label),
                        onSelected: (_) => provider.setJenis(key),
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
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDateRange,
                        icon: Icon(Icons.date_range_outlined, size: 17),
                        label: Text(
                          dateRange == null
                              ? 'Filter Rentang Tanggal'
                              : '${AppFormatters.formatTanggal(dateRange.start)} - ${AppFormatters.formatTanggal(dateRange.end)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(0, 40),
                          alignment: Alignment.centerLeft,
                          foregroundColor: dateRange == null
                              ? AppColors.textSecondary
                              : AppColors.primary,
                          side: BorderSide(
                            color: dateRange == null
                                ? AppColors.border
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    if (dateRange != null) ...[
                      SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: 'Hapus rentang tanggal',
                        onPressed: () => provider.setDateRange(null),
                        icon: Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Divider(),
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
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: provider.items.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        RiwayatAktivitasCard(item: provider.items[index]),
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
