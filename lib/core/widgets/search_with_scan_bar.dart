import 'package:flutter/material.dart';
import '../../features/scanner/presentation/pages/barcode_scanner_page.dart';
import '../theme/app_theme.dart';

/// Kolom pencarian reusable dengan tombol Scan Barcode di sisi kanan.
class SearchWithScanBar extends StatelessWidget {
  const SearchWithScanBar({
    super.key,
    required this.controller,
    this.hintText = 'Cari nama, brand, atau SKU...',
    this.onChanged,
    this.onScanResult,
    this.scannerTitle = 'Scan Barcode Produk',
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onScanResult;
  final String scannerTitle;

  Future<void> _handleScan(BuildContext context) async {
    final sku = await BarcodeScannerPage.scan(context, title: scannerTitle);
    if (sku == null || sku.trim().isEmpty) return;
    final trimmed = sku.trim();
    controller.text = trimmed;
    controller.selection = TextSelection.collapsed(offset: trimmed.length);
    onChanged?.call(trimmed);
    onScanResult?.call(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textMuted,
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 48,
          width: 48,
          child: FilledButton(
            onPressed: () => _handleScan(context),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded, size: 22),
          ),
        ),
      ],
    );
  }
}
