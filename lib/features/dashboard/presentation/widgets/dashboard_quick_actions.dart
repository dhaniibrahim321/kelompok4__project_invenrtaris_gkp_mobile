import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    super.key,
    required this.onScanProduct,
    required this.onBarangMasuk,
    required this.onPindahDisplay,
    required this.onKurangiStok,
    required this.onStockOpname,
  });

  final VoidCallback onScanProduct;
  final VoidCallback onBarangMasuk;
  final VoidCallback onPindahDisplay;
  final VoidCallback onKurangiStok;
  final VoidCallback onStockOpname;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _QuickActionChip(
            icon: Icons.qr_code_scanner_rounded,
            label: 'Scan Produk',
            bgColor: AppColors.primarySoft,
            fgColor: AppColors.primary,
            onTap: onScanProduct,
          ),
          const SizedBox(width: 10),
          _QuickActionChip(
            icon: Icons.add_box_outlined,
            label: 'Barang Masuk',
            bgColor: AppColors.successBg,
            fgColor: AppColors.successText,
            onTap: onBarangMasuk,
          ),
          const SizedBox(width: 10),
          _QuickActionChip(
            icon: Icons.move_down_rounded,
            label: 'Pindah Display',
            bgColor: AppColors.infoBg,
            fgColor: AppColors.infoText,
            onTap: onPindahDisplay,
          ),
          const SizedBox(width: 10),
          _QuickActionChip(
            icon: Icons.remove_shopping_cart_outlined,
            label: 'Kurangi Stok',
            bgColor: AppColors.warningBg,
            fgColor: AppColors.warningText,
            onTap: onKurangiStok,
          ),
          const SizedBox(width: 10),
          _QuickActionChip(
            icon: Icons.fact_check_outlined,
            label: 'Stock Opname',
            bgColor: AppColors.primarySoft,
            fgColor: AppColors.primary,
            onTap: onStockOpname,
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: fgColor),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
