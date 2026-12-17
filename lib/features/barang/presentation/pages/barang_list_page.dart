import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/barang.dart';
import '../providers/barang_provider.dart';
import '../widgets/barang_card.dart';
import 'barang_form_page.dart';

class BarangListPage extends StatefulWidget {
  const BarangListPage({super.key});

  @override
  State<BarangListPage> createState() => _BarangListPageState();
}

class _BarangListPageState extends State<BarangListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BarangProvider>().loadBarangList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Barang? barang}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => BarangFormPage(barang: barang)),
    );
    if (saved == true && mounted) {
      await context.read<BarangProvider>().loadBarangList();
    }
  }

  Future<void> _confirmDelete(Barang barang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Master Barang?'),
        content: Text(
          'Produk "${barang.namaBarang}" (SKU ${barang.sku}) akan diarsipkan secara aman (soft delete) tanpa menghapus riwayat transaksinya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerText,
            ),
            child: Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final provider = context.read<BarangProvider>();
    final ok = await provider.softDeleteBarang(barang.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '"${barang.namaBarang}" berhasil dihapus.'
              : provider.actionError ?? 'Gagal menghapus barang.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final items = provider.filteredItems;
    final kategoriList = provider.kategoriOptions;

    return Scaffold(
      appBar: AppBar(
        title: Text('Kelola Barang'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(
              child: StatusBadge(
                label: '${provider.items.length} SKU',
                variant: StatusBadgeVariant.purple,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add_rounded),
        label: Text('Tambah Barang'),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.items.isEmpty) {
            return LoadingView(message: 'Memuat master produk...');
          }

          if (provider.errorMessage != null && provider.items.isEmpty) {
            return ErrorState(
              message: provider.errorMessage!,
              onRetry: () => context.read<BarangProvider>().loadBarangList(),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<BarangProvider>().loadBarangList(),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 92),
              children: [
                SearchWithScanBar(
                  controller: _searchController,
                  hintText: 'Cari nama, brand, varian, atau SKU...',
                  scannerTitle: 'Scan Cari Master Barang',
                  onChanged: provider.setSearchQuery,
                  onScanResult: provider.setSearchQuery,
                ),
                if (kategoriList.length > 1) ...[
                  SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kategoriList.length,
                      separatorBuilder: (_, _) => SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final kategori = kategoriList[index];
                        final isSelected =
                            provider.selectedKategori == kategori;
                        return FilterChip(
                          selected: isSelected,
                          showCheckmark: false,
                          label: Text(kategori),
                          onSelected: (_) =>
                              provider.setSelectedKategori(kategori),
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
                ],
                SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: EmptyState(
                      icon: Icons.category_outlined,
                      title: provider.items.isEmpty
                          ? 'Belum Ada Master Barang'
                          : 'Barang Tidak Ditemukan',
                      subtitle: provider.items.isEmpty
                          ? 'Tekan tombol Tambah Barang untuk menambahkan produk kosmetik baru.'
                          : 'Ubah kata kunci pencarian atau kategori filter.',
                    ),
                  )
                else
                  ...items.map(
                    (barang) => Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: BarangCard(
                        barang: barang,
                        canDelete: isAdmin,
                        onEdit: () => _openForm(barang: barang),
                        onDelete: isAdmin ? () => _confirmDelete(barang) : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
