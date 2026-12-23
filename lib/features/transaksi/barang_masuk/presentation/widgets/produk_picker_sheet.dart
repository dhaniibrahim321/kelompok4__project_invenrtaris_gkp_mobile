import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../../../stok/presentation/providers/stok_provider.dart';
import '../../domain/entities/barang_masuk_produk.dart';
import '../providers/barang_masuk_provider.dart';

class ProdukPickerSheet extends StatefulWidget {
  const ProdukPickerSheet({super.key, this.selectedId});

  final int? selectedId;

  static Future<BarangMasukProduk?> show(
    BuildContext context, {
    int? selectedId,
  }) {
    return showModalBottomSheet<BarangMasukProduk>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ProdukPickerSheet(selectedId: selectedId),
    );
  }

  @override
  State<ProdukPickerSheet> createState() => _ProdukPickerSheetState();
}

class _ProdukPickerSheetState extends State<ProdukPickerSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BarangMasukProvider>().loadBarangOptions();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<BarangMasukProvider>().loadBarangOptions(query: value);
    });
  }

  Future<void> _handleScanSku(String sku) async {
    final provider = context.read<BarangMasukProvider>();
    final produk = await provider.findProdukBySku(sku);
    if (!mounted) return;

    if (produk == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produk dengan SKU "$sku" tidak ditemukan.')),
      );
      return;
    }

    Navigator.of(context).pop(produk);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangMasukProvider>();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Pilih Produk',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchWithScanBar(
              controller: _searchController,
              hintText: 'Cari nama barang, brand, atau SKU...',
              scannerTitle: 'Scan Barcode Produk Masuk',
              onChanged: _onSearchChanged,
              onScanResult: _handleScanSku,
            ),
          ),
          Divider(),
          Expanded(
            child: Builder(
              builder: (_) {
                if (provider.isLoadingBarang) {
                  return LoadingView(message: 'Memuat daftar produk...');
                }
                if (provider.barangError != null) {
                  return ErrorState(
                    message: provider.barangError!,
                    onRetry: () => provider.loadBarangOptions(
                      query: _searchController.text,
                    ),
                  );
                }
                if (provider.barangOptions.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Produk Tidak Ditemukan',
                    subtitle:
                        'Coba kata kunci lain atau pastikan produk sudah terdaftar di Kelola Barang.',
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    12,
                    12,
                    MediaQuery.of(context).padding.bottom + 84,
                  ),
                  itemCount: provider.barangOptions.length,
                  separatorBuilder: (_, _) => SizedBox(height: 6),
                  itemBuilder: (_, index) {
                    final item = provider.barangOptions[index];
                    final isSelected = item.id == widget.selectedId;
                    return Card(
                      color: isSelected
                          ? AppColors.primarySoft
                          : AppColors.surface,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => Navigator.of(context).pop(item),
                        leading: Builder(
                          builder: (context) {
                            final fotoUrl = context
                                .watch<StokProvider>()
                                .findProdukById(item.id)
                                ?.fotoUrl;
                            final hasImage =
                                fotoUrl != null && fotoUrl.trim().isNotEmpty;
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 40,
                                height: 40,
                                color: const Color(0xFFE2E8F0),
                                child: hasImage
                                    ? Image.network(
                                        fotoUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox.shrink(),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                        title: Text(
                          item.namaBarang,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          item.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textMuted,
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
