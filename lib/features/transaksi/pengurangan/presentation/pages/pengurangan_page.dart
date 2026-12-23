import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../../../stok/presentation/providers/stok_provider.dart';
import '../../domain/entities/kurangi_stok_params.dart';
import '../../domain/entities/pengurangan_kloter.dart';
import '../../domain/entities/pengurangan_produk.dart';
import '../providers/pengurangan_provider.dart';
import '../widgets/pengurangan_produk_picker_sheet.dart';
import '../widgets/riwayat_pengurangan_tab.dart';

class PenguranganPage extends StatefulWidget {
  const PenguranganPage({
    super.key,
    this.initialProduk,
    this.initialKloterId,
  });

  final PenguranganProduk? initialProduk;
  final int? initialKloterId;

  @override
  State<PenguranganPage> createState() => _PenguranganPageState();
}

class _PenguranganPageState extends State<PenguranganPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  PenguranganProduk? _selectedProduk;
  PenguranganKloter? _selectedKloter;
  String _alasan = 'terjual';
  String _lokasi = 'display';
  DateTime _tanggal = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<PenguranganProvider>();
      await provider.loadInitialData();
      if (!mounted) return;
      if (widget.initialProduk != null) {
        await _selectProduk(
          widget.initialProduk!,
          preferredKloterId: widget.initialKloterId,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _selectProduk(
    PenguranganProduk produk, {
    int? preferredKloterId,
  }) async {
    setState(() {
      _selectedProduk = produk;
      _selectedKloter = null;
    });
    final provider = context.read<PenguranganProvider>();
    await provider.loadKloterByBarang(produk.id);
    if (!mounted) return;

    final list = provider.kloterList;
    if (list.isEmpty) return;

    PenguranganKloter? picked;
    if (preferredKloterId != null) {
      for (final item in list) {
        if (item.id == preferredKloterId) {
          picked = item;
          break;
        }
      }
    }
    picked ??= list.firstWhere(
      (k) => k.stokPadaLokasi(_lokasi) > 0,
      orElse: () => list.first,
    );

    setState(() => _selectedKloter = picked);
  }

  Future<void> _pickProduk() async {
    final picked = await PenguranganProdukPickerSheet.show(
      context,
      selectedId: _selectedProduk?.id,
    );
    if (picked == null || !mounted) return;
    await _selectProduk(picked);
  }

  Future<void> _scanProduk() async {
    final sku = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Produk Pengurangan',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;

    final found = await context.read<PenguranganProvider>().findProdukBySku(
      sku,
    );
    if (!mounted) return;
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produk dengan SKU "$sku" tidak ditemukan.')),
      );
      return;
    }
    await _selectProduk(found);
  }

  Future<void> _pickTanggal() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked != null) {
      setState(() => _tanggal = picked);
    }
  }

  void _onAlasanChanged(String value) {
    setState(() {
      _alasan = value;
      if (value == 'terjual') {
        _lokasi = 'display';
      }
    });
  }

  Future<void> _submit() async {
    if (_selectedProduk == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilih produk terlebih dahulu.')),
      );
      return;
    }
    if (_selectedKloter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilih kloter stok terlebih dahulu.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final jumlah = int.parse(_jumlahController.text.trim());
    final provider = context.read<PenguranganProvider>();
    final result = await provider.submitPengurangan(
      KurangiStokParams(
        idKloter: _selectedKloter!.id,
        alasan: _alasan,
        lokasi: _lokasi,
        jumlah: jumlah,
        tanggal: _tanggal,
        catatan: _catatanController.text.trim().isEmpty
            ? null
            : _catatanController.text.trim(),
      ),
      idBarang: _selectedProduk!.id,
    );

    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.submitError ?? 'Gagal menyimpan pengurangan stok.',
          ),
        ),
      );
      return;
    }

    _jumlahController.clear();
    _catatanController.clear();

    final refreshedList = provider.kloterList;
    PenguranganKloter? updatedKloter;
    for (final k in refreshedList) {
      if (k.id == result.idKloter) {
        updatedKloter = k;
        break;
      }
    }
    setState(() => _selectedKloter = updatedKloter);

    final alasanLabel = result.alasan == 'terjual' ? 'Terjual' : 'Return';
    final lokasiLabel = result.lokasi == 'gudang' ? 'Gudang' : 'Display';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$alasanLabel ($lokasiLabel) tercatat. Sisa display: ${result.stokDisplay}, gudang: ${result.stokGudang}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PenguranganProvider>();
    final stokTersedia = _selectedKloter?.stokPadaLokasi(_lokasi) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pengurangan Stok'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Catat Pengurangan'),
            Tab(text: 'Riwayat'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                Text(
                  '1. Pilih Produk',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_selectedProduk == null)
                          Text(
                            'Belum ada produk dipilih. Cari dari daftar atau scan barcode SKU kemasan.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          )
                        else
                          Row(
                            children: [
                              Builder(
                                builder: (context) {
                                  final fotoUrl = context
                                      .watch<StokProvider>()
                                      .findProdukById(_selectedProduk!.id)
                                      ?.fotoUrl;
                                  final hasImage =
                                      fotoUrl != null &&
                                      fotoUrl.trim().isNotEmpty;
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 42,
                                      height: 42,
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
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedProduk!.namaBarang,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      '${_selectedProduk!.sku}${_selectedProduk!.brand.isNotEmpty ? ' • ${_selectedProduk!.brand}' : ''}${_selectedProduk!.varian.isNotEmpty ? ' • ${_selectedProduk!.varian}' : ''}',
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
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickProduk,
                                icon: Icon(Icons.search_rounded, size: 18),
                                label: Text(
                                  _selectedProduk == null
                                      ? 'Pilih Produk'
                                      : 'Ganti Produk',
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            FilledButton.icon(
                              onPressed: _scanProduk,
                              icon: Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 18,
                              ),
                              label: Text('Scan'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Kloter Stok (Urutan FEFO)',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                if (_selectedProduk == null)
                  _InfoPlaceholderBox(
                    message: 'Pilih produk dulu untuk menampilkan kloter stok.',
                  )
                else if (provider.isLoadingKloter)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.kloterError != null)
                  _InfoPlaceholderBox(message: provider.kloterError!)
                else if (provider.kloterList.isEmpty)
                  _InfoPlaceholderBox(
                    message: 'Produk ini belum memiliki kloter stok aktif.',
                  )
                else
                  Column(
                    children: provider.kloterList.map((kloter) {
                      final isSelected = _selectedKloter?.id == kloter.id;
                      final sisaHari = AppFormatters.sisaHari(
                        kloter.tanggalKedaluwarsa,
                      );
                      final isExpired = sisaHari <= 0;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () => setState(() => _selectedKloter = kloter),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primarySoft
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  size: 20,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        kloter.namaKloter,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'ED ${AppFormatters.formatTanggal(kloter.tanggalKedaluwarsa)} • Display ${kloter.stokDisplay} | Gudang ${kloter.stokGudang}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isExpired)
                                  StatusBadge(
                                    label: 'ED',
                                    variant: StatusBadgeVariant.danger,
                                  )
                                else if (sisaHari <= 30)
                                  StatusBadge(
                                    label: '$sisaHari hr',
                                    variant: StatusBadgeVariant.warning,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 16),
                Text(
                  'Alasan Pengurangan',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _alasan == 'terjual'
                          ? FilledButton.icon(
                              onPressed: () => _onAlasanChanged('terjual'),
                              icon: const Icon(
                                Icons.point_of_sale_rounded,
                                size: 18,
                              ),
                              label: const Text('Terjual'),
                            )
                          : OutlinedButton.icon(
                              onPressed: () => _onAlasanChanged('terjual'),
                              icon: const Icon(
                                Icons.point_of_sale_rounded,
                                size: 18,
                              ),
                              label: const Text('Terjual'),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _alasan == 'return'
                          ? FilledButton.icon(
                              onPressed: () => _onAlasanChanged('return'),
                              icon: const Icon(
                                Icons.assignment_return_outlined,
                                size: 18,
                              ),
                              label: const Text('Return'),
                            )
                          : OutlinedButton.icon(
                              onPressed: () => _onAlasanChanged('return'),
                              icon: const Icon(
                                Icons.assignment_return_outlined,
                                size: 18,
                              ),
                              label: const Text('Return'),
                            ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                  'Lokasi Stok',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _LokasiChoiceCard(
                        label: 'Display',
                        stok: _selectedKloter?.stokDisplay,
                        satuan: _selectedProduk?.satuan ?? 'pcs',
                        icon: Icons.storefront_outlined,
                        selected: _lokasi == 'display',
                        enabled: true,
                        onTap: () => setState(() => _lokasi = 'display'),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _LokasiChoiceCard(
                        label: 'Gudang',
                        stok: _selectedKloter?.stokGudang,
                        satuan: _selectedProduk?.satuan ?? 'pcs',
                        icon: Icons.warehouse_outlined,
                        selected: _lokasi == 'gudang',
                        enabled: _alasan == 'return',
                        onTap: _alasan == 'return'
                            ? () => setState(() => _lokasi = 'gudang')
                            : null,
                      ),
                    ),
                  ],
                ),
                if (_alasan == 'terjual')
                  Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Pengurangan penjualan diambil dari stok Display.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Jumlah Pengurangan',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_selectedKloter != null)
                      Text(
                        'Tersedia: $stokTersedia ${_selectedProduk?.satuan ?? 'pcs'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: stokTersedia > 0
                              ? AppColors.primary
                              : AppColors.dangerText,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: 'Masukkan jumlah (contoh: 2)',
                    suffixText: _selectedProduk?.satuan ?? 'pcs',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Jumlah wajib lebih dari 0.';
                    }
                    if (_selectedKloter != null && parsed > stokTersedia) {
                      return 'Jumlah melebihi stok $_lokasi ($stokTersedia).';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Text(
                  'Tanggal',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                InkWell(
                  onTap: _pickTanggal,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppFormatters.formatTanggalLengkap(_tanggal),
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.edit_calendar_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Catatan (Opsional)',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: _alasan == 'terjual'
                        ? 'Contoh: Penjualan kasir shift pagi'
                        : 'Contoh: Kemasan penyok / retur ke supplier',
                  ),
                ),
                SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: provider.isSubmitting ? null : _submit,
                  icon: provider.isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    provider.isSubmitting
                        ? 'Menyimpan...'
                        : 'Simpan Pengurangan Stok',
                  ),
                ),
              ],
            ),
          ),
          RiwayatPenguranganTab(filterSku: _selectedProduk?.sku),
        ],
      ),
    );
  }
}

class _InfoPlaceholderBox extends StatelessWidget {
  const _InfoPlaceholderBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }
}

class _LokasiChoiceCard extends StatelessWidget {
  const _LokasiChoiceCard({
    required this.label,
    required this.stok,
    required this.satuan,
    required this.icon,
    required this.selected,
    required this.enabled,
    this.onTap,
  });

  final String label;
  final int? stok;
  final String satuan;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = !enabled
        ? AppColors.scaffoldBg
        : selected
        ? AppColors.primarySoft
        : AppColors.surface;
    final borderColor = selected ? AppColors.primary : AppColors.border;
    final fg = !enabled
        ? AppColors.textMuted
        : selected
        ? AppColors.primary
        : AppColors.textPrimary;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: fg),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  if (stok != null)
                    Text(
                      '$stok $satuan',
                      style: TextStyle(
                        fontSize: 12,
                        color: enabled
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
