import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/barang_masuk_log.dart';
import '../providers/barang_masuk_provider.dart';

class RiwayatMasukTab extends StatelessWidget {
  const RiwayatMasukTab({super.key, this.filterSku});

  final String? filterSku;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangMasukProvider>();
    final sku = filterSku?.trim().toLowerCase();
    final items = (sku != null && sku.isNotEmpty)
        ? provider.riwayat.where((e) => e.sku.trim().toLowerCase() == sku).toList()
        : provider.riwayat;

    if (provider.isLoadingRiwayat && provider.riwayat.isEmpty) {
      return LoadingView(message: 'Memuat riwayat barang masuk...');
    }

    if (provider.riwayatError != null && provider.riwayat.isEmpty) {
      return ErrorState(
        message: provider.riwayatError!,
        onRetry: () => context.read<BarangMasukProvider>().loadRiwayat(),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<BarangMasukProvider>().loadRiwayat(),
        child: ListView(
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 80),
            EmptyState(
              icon: Icons.add_box_outlined,
              title: 'Belum Ada Riwayat Masuk',
              subtitle: sku != null && sku.isNotEmpty
                  ? 'Belum ada riwayat masuk untuk produk yang dipilih.'
                  : 'Catat penerimaan barang gudang pertama Anda pada tab Catat Masuk.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BarangMasukProvider>().loadRiwayat(),
      child: ListView.separated(
        padding: EdgeInsets.all(16),
        physics: AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10),
        itemBuilder: (_, index) => _RiwayatMasukCard(
          log: items[index],
        ),
      ),
    );
  }
}

class _RiwayatMasukCard extends StatelessWidget {
  const _RiwayatMasukCard({required this.log});

  final BarangMasukLog log;

  @override
  Widget build(BuildContext context) {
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
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'SKU: ${log.sku}',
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
                  label: '+${AppFormatters.formatAngka(log.jumlah)} ${log.satuan}',
                  variant: StatusBadgeVariant.success,
                ),
              ],
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: log.namaKloter,
                  variant: StatusBadgeVariant.purple,
                ),
                if (log.lokasiRak != null && log.lokasiRak!.isNotEmpty)
                  StatusBadge(
                    label: log.lokasiRak!,
                    variant: StatusBadgeVariant.neutral,
                    icon: Icons.shelves,
                  ),
                if (log.tanggalKedaluwarsa != null)
                  StatusBadge(
                    label: 'ED ${AppFormatters.formatTanggal(log.tanggalKedaluwarsa!)}',
                    variant: StatusBadgeVariant.info,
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
                  height: 1.35,
                ),
              ),
            ],
            SizedBox(height: 10),
            Divider(),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  log.namaPetugas,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${AppFormatters.formatTanggal(log.tanggalMasuk)} • ${AppFormatters.formatWaktu(log.createdAt)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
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
