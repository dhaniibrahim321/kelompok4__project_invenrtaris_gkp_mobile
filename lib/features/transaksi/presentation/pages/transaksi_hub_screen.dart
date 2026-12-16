import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/core_widgets.dart';

/// Hub utama Tab 3 (Transaksi) yang menyatukan seluruh alur mutasi stok
/// dan akses cepat ke Riwayat Aktivitas Gabungan.
///
/// Tiap anggota mengganti aksi `onTap` sesuai modul miliknya:
/// - Barang Masuk        : Dhani (`feat/barang-masuk`)
/// - Pindah ke Display   : Aiko  (`feat/pergerakan-barang`)
/// - Pengurangan Stok    : Indra (`feat/pengurangan-stok`)
/// - Riwayat Aktivitas   : Indra (`feat/riwayat`)
class TransaksiHubScreen extends StatelessWidget {
  const TransaksiHubScreen({super.key});

  void _showPendingNotice(BuildContext context, String moduleTitle, String branch) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$moduleTitle akan dihubungkan melalui branch $branch.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi Stok')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Operasional Gudang & Etalase',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Seluruh transaksi stok diproses atomik melalui PostgreSQL RPC Supabase.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _TransaksiMenuCard(
            icon: Icons.add_box_outlined,
            iconBg: AppColors.successBg,
            iconColor: AppColors.successText,
            title: 'Barang Masuk Gudang',
            subtitle: 'Catat penerimaan stok baru (kloter baru atau tambah kloter).',
            badgeLabel: 'Masuk',
            badgeVariant: StatusBadgeVariant.success,
            onTap: () => _showPendingNotice(
              context,
              'Barang Masuk Gudang',
              'feat/barang-masuk',
            ),
          ),
          const SizedBox(height: 12),
          _TransaksiMenuCard(
            icon: Icons.move_down_rounded,
            iconBg: AppColors.primarySoft,
            iconColor: AppColors.primary,
            title: 'Pindah Gudang ke Display',
            subtitle: 'Pindahkan stok ke etalase dengan prioritas FEFO.',
            badgeLabel: 'FEFO',
            badgeVariant: StatusBadgeVariant.purple,
            onTap: () => _showPendingNotice(
              context,
              'Pindah Gudang ke Display',
              'feat/pergerakan-barang',
            ),
          ),
          const SizedBox(height: 12),
          _TransaksiMenuCard(
            icon: Icons.remove_shopping_cart_outlined,
            iconBg: AppColors.warningBg,
            iconColor: AppColors.warningText,
            title: 'Pengurangan Stok',
            subtitle: 'Catat barang terjual (display) atau return (display/gudang).',
            badgeLabel: 'Terjual / Return',
            badgeVariant: StatusBadgeVariant.warning,
            onTap: () => _showPendingNotice(
              context,
              'Pengurangan Stok',
              'feat/pengurangan-stok',
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          _TransaksiMenuCard(
            icon: Icons.history_rounded,
            iconBg: AppColors.infoBg,
            iconColor: AppColors.infoText,
            title: 'Riwayat Aktivitas Gabungan',
            subtitle: 'Lihat seluruh log masuk, pergerakan, pengurangan, & opname.',
            badgeLabel: 'Log',
            badgeVariant: StatusBadgeVariant.info,
            onTap: () => _showPendingNotice(
              context,
              'Riwayat Aktivitas Gabungan',
              'feat/riwayat',
            ),
          ),
        ],
      ),
    );
  }
}

class _TransaksiMenuCard extends StatelessWidget {
  const _TransaksiMenuCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeVariant,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final StatusBadgeVariant badgeVariant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(label: badgeLabel, variant: badgeVariant),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
