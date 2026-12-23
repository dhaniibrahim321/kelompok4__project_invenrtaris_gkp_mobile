import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../../../stok/presentation/providers/stok_provider.dart';
import '../../domain/entities/pengurangan_produk.dart';
import '../providers/pengurangan_provider.dart';

class PenguranganProdukPickerSheet extends StatefulWidget {
  const PenguranganProdukPickerSheet({super.key, this.selectedId});

  final int? selectedId;

  static Future<PenguranganProduk?> show(
    BuildContext context, {
    int? selectedId,
  }) {
    return showModalBottomSheet<PenguranganProduk>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PenguranganProdukPickerSheet(selectedId: selectedId),
    );
  }

  @override
  State<PenguranganProdukPickerSheet> createState() =>
      _PenguranganProdukPickerSheetState();
}

class _PenguranganProdukPickerSheetState
    extends State<PenguranganProdukPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PenguranganProvider>().loadBarangOptions();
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
    _debounce = Timer(Duration(milliseconds: 280), () {
      if (!mounted) return;
      context.read<PenguranganProvider>().loadBarangOptions(query: value);
    });
  }

  Future<void> _onScanResult(String sku) async {
    final provider = context.read<PenguranganProvider>();
    final found = await provider.findProdukBySku(sku);
    if (!mounted) return;
    if (found != null) {
      Navigator.of(context).pop(found);
      return;
    }
    await provider.loadBarangOptions(query: sku);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PenguranganProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilih Produk',
                      style: TextStyle(
                        fontSize: 16,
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
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SearchWithScanBar(
                controller: _searchController,
                hintText: 'Cari nama produk, brand, atau SKU...',
                scannerTitle: 'Scan Barcode Produk',
                onChanged: _onSearchChanged,
                onScanResult: _onScanResult,
              ),
            ),
            SizedBox(height: 12),
            Divider(),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (provider.isLoadingProduk &&
                      provider.produkOptions.isEmpty) {
                    return LoadingView(message: 'Memuat daftar produk...');
                  }
                  if (provider.produkError != null &&
                      provider.produkOptions.isEmpty) {
                    return ErrorState(
                      message: provider.produkError!,
                      onRetry: () => context
                          .read<PenguranganProvider>()
                          .loadBarangOptions(query: _searchController.text),
                    );
                  }
                  if (provider.produkOptions.isEmpty) {
                    return EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'Produk Tidak Ditemukan',
                      subtitle:
                          'Coba kata kunci lain atau scan barcode SKU produk.',
                    );
                  }

                  return ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      12,
                      12,
                      12,
                      MediaQuery.of(context).padding.bottom + 84,
                    ),
                    itemCount: provider.produkOptions.length,
                    separatorBuilder: (_, _) => SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = provider.produkOptions[index];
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
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            'SKU: ${item.sku}${item.brand.isNotEmpty ? ' • ${item.brand}' : ''}${item.varian.isNotEmpty ? ' • ${item.varian}' : ''}',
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
        );
      },
    );
  }
}
