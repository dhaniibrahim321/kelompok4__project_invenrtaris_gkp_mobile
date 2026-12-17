import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/kloter_stok.dart';

class KloterFefoCard extends StatelessWidget {
  const KloterFefoCard({
    super.key,
    required this.kloter,
    required this.satuan,
    required this.isFefoPriority,
    this.onPindahDisplay,
    this.onKurangiStok,
  });

  final KloterStok kloter;
  final String satuan;
  final bool isFefoPriority;
  final VoidCallback? onPindahDisplay;
  final VoidCallback? onKurangiStok;

  @override
  Widget build(BuildContext context) {
    final sisaHari = AppFormatters.sisaHari(kloter.tanggalKedaluwarsa);
    final isExpired = sisaHari <= 0;
    final isNearEd = sisaHari > 0 && sisaHari <= 30;
    final hasStock = kloter.totalStok > 0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        kloter.namaKloter,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (isFefoPriority) ...[
                        SizedBox(width: 8),
                        StatusBadge(
                          label: 'Prioritas FEFO',
                          variant: StatusBadgeVariant.purple,
                        ),
                      ],
                    ],
                  ),
                ),
                if (isExpired)
                  StatusBadge(
                    label: 'Kedaluwarsa',
                    variant: StatusBadgeVariant.danger,
                    icon: Icons.warning_amber_rounded,
                  )
                else if (isNearEd)
                  StatusBadge(
                    label: '$sisaHari hari lagi',
                    variant: StatusBadgeVariant.warning,
                    icon: Icons.schedule_rounded,
                  )
                else
                  StatusBadge(
                    label: 'Aman',
                    variant: StatusBadgeVariant.success,
                  ),
              ],
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _MetaInfo(
                  icon: Icons.event_outlined,
                  text:
                      'ED: ${AppFormatters.formatTanggal(kloter.tanggalKedaluwarsa)}',
                ),
                if (kloter.lokasiRak != null && kloter.lokasiRak!.isNotEmpty)
                  _MetaInfo(
                    icon: Icons.place_outlined,
                    text: kloter.lokasiRak!,
                  ),
                _MetaInfo(
                  icon: Icons.inventory_outlined,
                  text:
                      'Awal: ${AppFormatters.formatAngka(kloter.jumlahAwal)} $satuan',
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _LokasiBox(
                    label: 'Stok Gudang',
                    value:
                        '${AppFormatters.formatAngka(kloter.stokGudang)} $satuan',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _LokasiBox(
                    label: 'Stok Display',
                    value:
                        '${AppFormatters.formatAngka(kloter.stokDisplay)} $satuan',
                  ),
                ),
              ],
            ),
            if (hasStock) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isExpired || kloter.stokGudang <= 0
                          ? null
                          : onPindahDisplay,
                      icon: Icon(Icons.move_down_rounded, size: 16),
                      label: Text('Pindah Display'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, 40),
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        textStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onKurangiStok,
                      icon: Icon(
                        Icons.remove_shopping_cart_outlined,
                        size: 16,
                      ),
                      label: Text('Kurangi Stok'),
                      style: FilledButton.styleFrom(
                        minimumSize: Size(0, 40),
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        backgroundColor: AppColors.warningBg,
                        foregroundColor: AppColors.warningText,
                        textStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaInfo extends StatelessWidget {
  const _MetaInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _LokasiBox extends StatelessWidget {
  const _LokasiBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
