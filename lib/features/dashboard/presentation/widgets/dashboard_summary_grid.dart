import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/dashboard_summary.dart';

class DashboardSummaryGrid extends StatelessWidget {
  const DashboardSummaryGrid({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _KpiCard(
          label: 'Total Produk',
          value: AppFormatters.formatAngka(summary.totalProduk),
          subtitle: 'SKU aktif',
          icon: Icons.category_outlined,
          iconBg: AppColors.primarySoft,
          iconColor: AppColors.primary,
        ),
        _KpiCard(
          label: 'Stok Gudang',
          value: AppFormatters.formatAngka(summary.totalStokGudang),
          subtitle: 'Display: ${AppFormatters.formatAngka(summary.totalStokDisplay)} pcs',
          icon: Icons.warehouse_outlined,
          iconBg: AppColors.infoBg,
          iconColor: AppColors.infoText,
        ),
        _KpiCard(
          label: 'Stok Menipis',
          value: AppFormatters.formatAngka(summary.jumlahMenipis),
          subtitle: 'Habis: ${AppFormatters.formatAngka(summary.jumlahHabis)} produk',
          icon: Icons.warning_amber_rounded,
          iconBg: AppColors.warningBg,
          iconColor: AppColors.warningText,
        ),
        _KpiCard(
          label: 'Hampir Kedaluwarsa',
          value: AppFormatters.formatAngka(summary.jumlahHampirEd),
          subtitle: 'ED <= 30 hari (${summary.jumlahKedaluwarsa} lewat)',
          icon: Icons.event_busy_outlined,
          iconBg: AppColors.dangerBg,
          iconColor: AppColors.dangerText,
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
