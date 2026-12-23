import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/stok_produk.dart';

class StokProdukCard extends StatelessWidget {
  const StokProdukCard({
    super.key,
    required this.produk,
    required this.onTap,
  });

  final StokProduk produk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final edTerdekat = produk.edTerdekat;
    final sisaHariEd = edTerdekat == null
        ? null
        : AppFormatters.sisaHari(edTerdekat);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProdukThumbnail(
                    fotoUrl: produk.fotoUrl,
                    namaBarang: produk.namaBarang,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                produk.namaBarang,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            StatusBadge.fromStokStatus(produk.statusStok),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          produk.subtitleRingkas.isEmpty
                              ? '${produk.kategori} • SKU ${produk.sku}'
                              : '${produk.subtitleRingkas} • SKU ${produk.sku}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Gudang: ${AppFormatters.formatAngka(produk.totalGudang)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Display: ${AppFormatters.formatAngka(produk.totalDisplay)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Total: ${AppFormatters.formatAngka(produk.totalStok)} ${produk.satuan}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.layers_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '${produk.jumlahKloterAktif} kloter aktif',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Spacer(),
                  if (edTerdekat != null && sisaHariEd != null)
                    _EdPill(edDate: edTerdekat, sisaHari: sisaHariEd)
                  else
                    Text(
                      'Belum ada kloter aktif',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProdukThumbnail extends StatelessWidget {
  const _ProdukThumbnail({
    required this.fotoUrl,
    required this.namaBarang,
  });

  final String? fotoUrl;
  final String namaBarang;

  @override
  Widget build(BuildContext context) {
    final initial = namaBarang.trim().isEmpty
        ? '?'
        : namaBarang.trim()[0].toUpperCase();

    if (fotoUrl != null && fotoUrl!.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          fotoUrl!,
          width: 46,
          height: 46,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _InitialBox(initial: initial),
        ),
      );
    }
    return _InitialBox(initial: initial);
  }
}

class _InitialBox extends StatelessWidget {
  const _InitialBox({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

class _StockCountColumn extends StatelessWidget {
  const _StockCountColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primary : AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDividerLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: EdgeInsets.symmetric(horizontal: 10),
      color: AppColors.border,
    );
  }
}

class _EdPill extends StatelessWidget {
  const _EdPill({required this.edDate, required this.sisaHari});

  final DateTime edDate;
  final int sisaHari;

  @override
  Widget build(BuildContext context) {
    if (sisaHari <= 0) {
      return StatusBadge(
        label: 'Kedaluwarsa',
        variant: StatusBadgeVariant.danger,
        icon: Icons.warning_amber_rounded,
      );
    }
    if (sisaHari <= 30) {
      return StatusBadge(
        label: 'ED $sisaHari hari',
        variant: StatusBadgeVariant.warning,
        icon: Icons.schedule_rounded,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_outlined, size: 13.5, color: AppColors.textMuted),
        SizedBox(width: 4),
        Text(
          'ED ${AppFormatters.formatTanggal(edDate)}',
          style: TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
