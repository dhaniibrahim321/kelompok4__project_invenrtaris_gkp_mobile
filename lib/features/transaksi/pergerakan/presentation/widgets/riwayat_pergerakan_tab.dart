import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/pergerakan_log.dart';
import '../providers/pergerakan_provider.dart';

class RiwayatPergerakanTab extends StatelessWidget {
  const RiwayatPergerakanTab({super.key, this.filterSku});

  final String? filterSku;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PergerakanProvider>();
    final sku = filterSku?.trim().toLowerCase();
    final items = (sku != null && sku.isNotEmpty)
        ? provider.riwayatList
            .where((e) => e.sku.trim().toLowerCase() == sku)
            .toList()
        : provider.riwayatList;

    if (provider.isLoadingRiwayat && provider.riwayatList.isEmpty) {
      return LoadingView(message: 'Memuat riwayat perpindahan...');
    }

    if (provider.riwayatError != null && provider.riwayatList.isEmpty) {
      return ErrorState(
        message: provider.riwayatError!,
        onRetry: () => context.read<PergerakanProvider>().loadRiwayat(),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<PergerakanProvider>().loadRiwayat(),
        child: ListView(
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 60),
            EmptyState(
              icon: Icons.move_down_rounded,
              title: 'Belum Ada Riwayat Perpindahan',
              subtitle: sku != null && sku.isNotEmpty
                  ? 'Belum ada riwayat perpindahan untuk produk yang dipilih.'
                  : 'Catatan perpindahan stok dari gudang ke rak display akan tampil di sini.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PergerakanProvider>().loadRiwayat(),
      child: ListView.separated(
        padding: EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10),
        itemBuilder: (context, index) =>
            _PergerakanLogCard(log: items[index]),
      ),
    );
  }
}

class _PergerakanLogCard extends StatelessWidget {
  const _PergerakanLogCard({required this.log});

  final PergerakanLog log;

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
                  label:
                      '${AppFormatters.formatAngka(log.jumlahPindah)} ${log.satuan}',
                  variant: StatusBadgeVariant.purple,
                  icon: Icons.move_down_rounded,
                ),
              ],
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: 'Gudang -> Display',
                  variant: StatusBadgeVariant.neutral,
                ),
                if (log.letakRak != null && log.letakRak!.isNotEmpty)
                  StatusBadge(
                    label: log.letakRak!,
                    variant: StatusBadgeVariant.info,
                    icon: Icons.place_outlined,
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
            SizedBox(height: 10),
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
                  '${AppFormatters.formatTanggal(log.tanggalPindah)} • ${AppFormatters.formatWaktu(log.createdAt)}',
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
