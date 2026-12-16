import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../providers/auth_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Keluar dari Akun?'),
        content: Text('Anda perlu masuk kembali untuk mengakses data inventaris.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerText,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().signOut();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Profil')),
        body: EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Sesi Tidak Ditemukan',
          subtitle: 'Silakan masuk kembali menggunakan akun Anda.',
        ),
      );
    }

    final accessItems = <String>[
      'Dashboard, Stok Barang, & Scan Barcode SKU',
      'Barang Masuk Gudang & Pindah Gudang ke Display (FEFO)',
      'Pengurangan Stok (Terjual / Return) & Stock Opname',
      'Tambah & Edit Master Barang',
      if (user.isAdmin) 'Hapus Master Barang (Soft Delete khusus Admin)',
    ];

    return Scaffold(
      appBar: AppBar(title: Text('Profil Akun')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      user.initial,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.nama,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '@${user.username}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8),
                        StatusBadge(
                          label: user.roleLabel,
                          variant: user.isAdmin
                              ? StatusBadgeVariant.purple
                              : StatusBadgeVariant.info,
                          icon: user.isAdmin
                              ? Icons.admin_panel_settings_outlined
                              : Icons.badge_outlined,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 14),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hak Akses Mobile',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 12),
                  ...accessItems.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: AppColors.successText,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Terdaftar sejak',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        AppFormatters.formatTanggal(user.createdAt),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: auth.isLoading ? null : () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.dangerText,
              side: BorderSide(
                color: AppColors.dangerText.withValues(alpha: 0.4),
              ),
            ),
            icon: Icon(Icons.logout_rounded, size: 19),
            label: Text('Keluar dari Akun'),
          ),
        ],
      ),
    );
  }
}
