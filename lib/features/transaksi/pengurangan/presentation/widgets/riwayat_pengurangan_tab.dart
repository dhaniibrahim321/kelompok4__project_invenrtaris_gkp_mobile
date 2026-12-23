import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/pengurangan_log.dart';
import '../providers/pengurangan_provider.dart';

class RiwayatPenguranganTab extends StatelessWidget {
  const RiwayatPenguranganTab({super.key, this.filterSku});

  final String? filterSku;

  static const _filters = <(String, String)>[
    ('semua', 'Semua'),
    ('terjual', 'Terjual'),
    ('return', 'Return'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PenguranganProvider>();
    final sku = filterSku?.trim().toLowerCase();
    final items = (sku != null && sku.isNotEmpty)
        ? provider.riwayatList
            .where((e) => e.sku.trim().toLowerCase() == sku)
            .toList()
        : provider.riwayatList;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: _filters.map((entry) {
              final (key, label) = entry;
              final isSelected = provider.filterAlasan == key;
              return Padding(
                padding: EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: isSelected,
                  showCheckmark: false,
                  label: Text(label),
                  onSelected: (_) => provider.setFilterAlasan(key),
                  selectedColor: AppColors.primarySoft,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              if (provider.isLoadingRiwayat && provider.riwayatList.isEmpty) {
                return LoadingView(message: 'Memuat riwayat pengurangan...');
              }

              if (provider.riwayatError != null &&
                  provider.riwayatList.isEmpty) {
                return ErrorState(
                  message: provider.riwayatError!,
                  onRetry: () =>
                      context.read<PenguranganProvider>().loadRiwayat(),
                );
              }

              if (items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<PenguranganProvider>().loadRiwayat(),
                  child: ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 60),
                      EmptyState(
                        icon: Icons.remove_shopping_cart_outlined,
                        title: 'Belum Ada Riwayat Pengurangan',
                        subtitle: sku != null && sku.isNotEmpty
                            ? 'Belum ada riwayat pengurangan untuk produk yang dipilih.'
                            : 'Catatan pengurangan stok (terjual atau return) akan tampil di sini.',
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () =>
                    context.read<PenguranganProvider>().loadRiwayat(),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _PenguranganLogCard(log: items[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PenguranganLogCard extends StatelessWidget {
  const _PenguranganLogCard({required this.log});

  final PenguranganLog log;

  @override
  Widget build(BuildContext context) {
    final isTerjual = log.alasan == 'terjual';
    final lokasiLabel = log.lokasi == 'gudang' ? 'Gudang' : 'Display';

    return Card(
      child: Padding(
        padding: EdgeInsets.all(14),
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
                      Text(
                        log.namaBarang,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${log.namaKloter} • SKU ${log.sku}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                StatusBadge(
                  label: isTerjual ? 'Terjual' : 'Return',
                  variant: isTerjual
                      ? StatusBadgeVariant.info
                      : StatusBadgeVariant.warning,
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '-${AppFormatters.formatAngka(log.jumlah)} ${log.satuan}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dangerText,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                SizedBox(width: 8),
                StatusBadge(
                  label: lokasiLabel,
                  variant: StatusBadgeVariant.neutral,
                  icon: log.lokasi == 'gudang'
                      ? Icons.warehouse_outlined
                      : Icons.storefront_outlined,
                ),
                Spacer(),
                Text(
                  AppFormatters.formatTanggal(log.tanggal),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (log.catatan != null && log.catatan!.isNotEmpty) ...[
              SizedBox(height: 8),
              Text(
                log.catatan!,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 4),
                Text(
                  log.namaPetugas,
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                Spacer(),
                Text(
                  AppFormatters.formatWaktu(log.createdAt),
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
