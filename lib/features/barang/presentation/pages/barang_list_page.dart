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
  bool _isCollapsed = false;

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
        title: const Text('Kelola Barang'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${provider.items.length} SKU',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 96),
        child: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Barang'),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 240),
              firstCurve: Curves.easeInOutCubic,
              secondCurve: Curves.easeInOutCubic,
              sizeCurve: Curves.easeInOutCubic,
              crossFadeState: _isCollapsed
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              secondChild: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Filter: ${provider.selectedKategori}${provider.searchQuery.trim().isNotEmpty ? ' • "${provider.searchQuery.trim()}"' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              firstChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchWithScanBar(
                  controller: _searchController,
                  hintText: 'Cari nama, brand, varian, atau SKU...',
                  scannerTitle: 'Scan Cari Master Barang',
                  onChanged: provider.setSearchQuery,
                  onScanResult: provider.setSearchQuery,
                ),
                if (kategoriList.length > 1) ...[
                  const SizedBox(height: 10),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: kategoriList.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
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
                          backgroundColor: Colors.white,
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 1,
                            ),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        );
                      },
                    ),
                  ),
                  ),
                ],
              ],
            ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && provider.items.isEmpty) {
                  return LoadingView(message: 'Memuat master produk...');
                }

                if (provider.errorMessage != null && provider.items.isEmpty) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: () =>
                        context.read<BarangProvider>().loadBarangList(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<BarangProvider>().loadBarangList(),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.vertical) {
                        final shouldCollapse = notification.metrics.pixels > 16;
                        if (shouldCollapse != _isCollapsed) {
                          setState(() => _isCollapsed = shouldCollapse);
                        }
                      }
                      return false;
                    },
                    child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                    children: [
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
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
                            padding: const EdgeInsets.only(bottom: 10),
                            child: BarangCard(
                              barang: barang,
                              canDelete: isAdmin,
                              onEdit: () => _openForm(barang: barang),
                              onDelete:
                                  isAdmin ? () => _confirmDelete(barang) : null,
                            ),
                          ),
                        ),
                    ],
                    ),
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
