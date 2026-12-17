import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/barang.dart';

class BarangCard extends StatelessWidget {
  const BarangCard({
    super.key,
    required this.barang,
    required this.canDelete,
    required this.onEdit,
    this.onDelete,
  });

  final Barang barang;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BarangThumbnail(
                fotoUrl: barang.fotoUrl,
                namaBarang: barang.namaBarang,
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
                            barang.namaBarang,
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
                        StatusBadge(
                          label: barang.kategori,
                          variant: StatusBadgeVariant.purple,
                        ),
                      ],
                    ),
                    if (barang.subtitleRingkas.isNotEmpty) ...[
                      SizedBox(height: 3),
                      Text(
                        barang.subtitleRingkas,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _InfoChip(
                          icon: Icons.qr_code_2_rounded,
                          text: barang.sku,
                        ),
                        _InfoChip(
                          icon: Icons.warning_amber_outlined,
                          text: 'Min ${barang.stokMinimum} ${barang.satuan}',
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: Icon(Icons.edit_outlined, size: 15),
                          label: Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(0, 34),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            textStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (canDelete) ...[
                          SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: onDelete,
                            icon: Icon(Icons.delete_outline_rounded, size: 15),
                            label: Text('Hapus'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size(0, 34),
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              foregroundColor: AppColors.dangerText,
                              side: BorderSide(color: AppColors.dangerBg),
                              backgroundColor: AppColors.dangerBg,
                              textStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarangThumbnail extends StatelessWidget {
  const _BarangThumbnail({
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
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          fotoUrl!,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _InitialAvatar(initial: initial),
        ),
      );
    }
    return _InitialAvatar(initial: initial);
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: AppColors.textMuted),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
