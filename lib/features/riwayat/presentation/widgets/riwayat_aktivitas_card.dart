import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/riwayat_aktivitas.dart';

class RiwayatAktivitasCard extends StatelessWidget {
  const RiwayatAktivitasCard({super.key, required this.item});

  final RiwayatAktivitas item;

  (String, StatusBadgeVariant, IconData) _jenisVisual() {
    return switch (item.jenis) {
      'masuk' => (
        'Barang Masuk',
        StatusBadgeVariant.success,
        Icons.add_box_outlined,
      ),
      'pergerakan' => (
        'Pindah Display',
        StatusBadgeVariant.purple,
        Icons.move_down_rounded,
      ),
      'terjual' => (
        'Terjual',
        StatusBadgeVariant.info,
        Icons.point_of_sale_rounded,
      ),
      'return' => (
        'Return',
        StatusBadgeVariant.warning,
        Icons.assignment_return_outlined,
      ),
      'opname' => (
        'Stock Opname',
        StatusBadgeVariant.neutral,
        Icons.fact_check_outlined,
      ),
      _ => (item.jenis, StatusBadgeVariant.neutral, Icons.history_rounded),
    };
  }

  (String, Color) _jumlahDisplay() {
    final absVal = AppFormatters.formatAngka(item.jumlah.abs());
    return switch (item.jenis) {
      'masuk' => ('+$absVal pcs', AppColors.successText),
      'pergerakan' => ('$absVal pcs', AppColors.primary),
      'terjual' || 'return' => ('-$absVal pcs', AppColors.dangerText),
      'opname' => (
        item.jumlah > 0
            ? '+$absVal pcs'
            : item.jumlah < 0
            ? '-$absVal pcs'
            : '0 pcs',
        item.jumlah == 0
            ? AppColors.successText
            : item.jumlah < 0
            ? AppColors.dangerText
            : AppColors.warningText,
      ),
      _ => ('$absVal pcs', AppColors.textPrimary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (jenisLabel, jenisVariant, jenisIcon) = _jenisVisual();
    final (jumlahText, jumlahColor) = _jumlahDisplay();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: jenisLabel,
                  variant: jenisVariant,
                  icon: jenisIcon,
                ),
                if (item.jenis == 'opname' && item.status != null) ...[
                  SizedBox(width: 6),
                  StatusBadge.fromOpnameStatus(item.status!),
                ],
                Spacer(),
                Text(
                  jumlahText,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: jumlahColor,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              item.namaBarang,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.25,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '${item.namaKloter} • SKU ${item.sku} • ${item.lokasi}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (item.catatan != null && item.catatan!.isNotEmpty) ...[
              SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.catatan!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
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
                Expanded(
                  child: Text(
                    item.namaPetugas,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Icon(
                  Icons.schedule_rounded,
                  size: 13.5,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 4),
                Text(
                  '${AppFormatters.formatTanggal(item.tanggal)} • ${AppFormatters.formatWaktu(item.createdAt)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                    fontFeatures: [FontFeature.tabularFigures()],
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
