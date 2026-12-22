import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../../transaksi/barang_masuk/domain/entities/barang_masuk_produk.dart';
import '../../../transaksi/barang_masuk/presentation/pages/barang_masuk_page.dart';
import '../../../transaksi/pengurangan/domain/entities/pengurangan_produk.dart';
import '../../../transaksi/pengurangan/presentation/pages/pengurangan_page.dart';
import '../../../transaksi/pergerakan/domain/entities/pergerakan_produk.dart';
import '../../../transaksi/pergerakan/presentation/pages/pergerakan_page.dart';
import '../../domain/entities/kloter_stok.dart';
import '../../domain/entities/stok_produk.dart';
import '../providers/stok_provider.dart';
import '../widgets/kloter_fefo_card.dart';

class StokDetailPage extends StatefulWidget {
  const StokDetailPage({super.key, required this.produk});

  final StokProduk produk;

  @override
  State<StokDetailPage> createState() => _StokDetailPageState();
}

class _StokDetailPageState extends State<StokDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StokProvider>().loadKloterDetail(widget.produk.idBarang);
    });
  }

  Future<void> _refresh() async {
    final provider = context.read<StokProvider>();
    await Future.wait([
      provider.loadStok(),
      provider.loadKloterDetail(widget.produk.idBarang),
    ]);
  }

  Future<void> _openBarangMasuk(StokProduk produk) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BarangMasukPage(
          initialProduk: BarangMasukProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
        ),
      ),
    );
    if (!mounted) return;
    await _refresh();
  }

  Future<void> _openPergerakan(StokProduk produk, {int? kloterId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PergerakanPage(
          initialProduk: PergerakanProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
          initialKloterId: kloterId,
        ),
      ),
    );
    if (!mounted) return;
    await _refresh();
  }

  Future<void> _openPengurangan(StokProduk produk, {int? kloterId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PenguranganPage(
          initialProduk: PenguranganProduk(
            id: produk.idBarang,
            sku: produk.sku,
            namaBarang: produk.namaBarang,
            brand: produk.brand,
            varian: produk.varian,
            satuan: produk.satuan,
          ),
          initialKloterId: kloterId,
        ),
      ),
    );
    if (!mounted) return;
    await _refresh();
  }

  int? _resolveFefoPriorityId(List<KloterStok> kloters) {
    for (final k in kloters) {
      final notExpired = AppFormatters.sisaHari(k.tanggalKedaluwarsa) > 0;
      if (notExpired && k.totalStok > 0) return k.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StokProvider>();
    final produk =
        provider.findProdukById(widget.produk.idBarang) ?? widget.produk;
    final kloters = provider.kloterList;
    final fefoPriorityId = _resolveFefoPriorityId(kloters);

    return Scaffold(
      appBar: AppBar(title: Text('Detail Stok & Kloter')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                produk.namaBarang,
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  height: 1.25,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                produk.subtitleRingkas.isEmpty
                                    ? produk.kategori
                                    : '${produk.subtitleRingkas} • ${produk.kategori}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        StatusBadge.fromStokStatus(produk.statusStok),
                      ],
                    ),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          label: 'SKU ${produk.sku}',
                          variant: StatusBadgeVariant.neutral,
                          icon: Icons.qr_code_2_rounded,
                        ),
                        StatusBadge(
                          label: 'Min. ${produk.stokMinimum} ${produk.satuan}',
                          variant: StatusBadgeVariant.info,
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailMetricTile(
                            label: 'Gudang',
                            value: AppFormatters.formatAngka(
                              produk.totalGudang,
                            ),
                            unit: produk.satuan,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _DetailMetricTile(
                            label: 'Display',
                            value: AppFormatters.formatAngka(
                              produk.totalDisplay,
                            ),
                            unit: produk.satuan,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _DetailMetricTile(
                            label: 'Total',
                            value: AppFormatters.formatAngka(produk.totalStok),
                            unit: produk.satuan,
                            accent: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openBarangMasuk(produk),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(Icons.add_box_outlined, size: 16),
                            label: const Text(
                              'Masuk Gudang',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openPergerakan(produk),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(Icons.move_down_rounded, size: 16),
                            label: const Text(
                              'Pindah Display',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openPengurangan(produk),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(
                              Icons.remove_shopping_cart_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Kurangi Stok',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daftar Kloter (Urutan FEFO)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                StatusBadge(
                  label: '${kloters.length} kloter',
                  variant: StatusBadgeVariant.purple,
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              'Kloter dengan tanggal kedaluwarsa terdekat ditampilkan paling atas.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            SizedBox(height: 12),
            if (provider.isLoadingKloter && kloters.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: LoadingView(message: 'Memuat daftar kloter...'),
              )
            else if (provider.kloterErrorMessage != null && kloters.isEmpty)
              ErrorState(
                message: provider.kloterErrorMessage!,
                onRetry: () => context
                    .read<StokProvider>()
                    .loadKloterDetail(widget.produk.idBarang),
              )
            else if (kloters.isEmpty)
              EmptyState(
                icon: Icons.layers_clear_outlined,
                title: 'Belum Ada Kloter',
                subtitle:
                    'Produk ini belum memiliki catatan kloter stok di gudang.',
              )
            else
              ...kloters.map(
                (kloter) => Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: KloterFefoCard(
                    kloter: kloter,
                    satuan: produk.satuan,
                    isFefoPriority: kloter.id == fefoPriorityId,
                    onPindahDisplay: () =>
                        _openPergerakan(produk, kloterId: kloter.id),
                    onKurangiStok: () =>
                        _openPengurangan(produk, kloterId: kloter.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailMetricTile extends StatelessWidget {
  const _DetailMetricTile({
    required this.label,
    required this.value,
    required this.unit,
    this.accent = false,
  });

  final String label;
  final String value;
  final String unit;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: accent ? AppColors.primarySoft : AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accent ? AppColors.lavender : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: accent ? AppColors.primary : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '$value $unit',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: accent ? AppColors.primary : AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
