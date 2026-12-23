import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../../../stok/presentation/providers/stok_provider.dart';
import '../../domain/entities/kloter_gudang.dart';
import '../../domain/entities/pergerakan_produk.dart';
import '../../domain/entities/pindah_stok_params.dart';
import '../providers/pergerakan_provider.dart';
import '../widgets/pergerakan_produk_picker_sheet.dart';
import '../widgets/riwayat_pergerakan_tab.dart';

class PergerakanPage extends StatefulWidget {
  const PergerakanPage({
    super.key,
    this.initialProduk,
    this.initialKloterId,
  });

  final PergerakanProduk? initialProduk;
  final int? initialKloterId;

  @override
  State<PergerakanPage> createState() => _PergerakanPageState();
}

class _PergerakanPageState extends State<PergerakanPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _letakRakController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  PergerakanProduk? _selectedProduk;
  KloterGudang? _selectedKloter;
  DateTime _tanggalPindah = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<PergerakanProvider>();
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
    _letakRakController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _selectProduk(
    PergerakanProduk produk, {
    int? preferredKloterId,
  }) async {
    setState(() {
      _selectedProduk = produk;
      _selectedKloter = null;
    });

    final provider = context.read<PergerakanProvider>();
    await provider.loadKloterGudang(produk.id);
    if (!mounted) return;

    final kloters = provider.kloterList;
    KloterGudang? autoPicked;

    if (preferredKloterId != null) {
      for (final k in kloters) {
        if (k.id == preferredKloterId && k.dapatDipindahkan) {
          autoPicked = k;
          break;
        }
      }
    }

    autoPicked ??= kloters.cast<KloterGudang?>().firstWhere(
      (k) => k != null && k.dapatDipindahkan,
      orElse: () => null,
    );

    setState(() => _selectedKloter = autoPicked);
  }

  Future<void> _pickProduk() async {
    final picked = await PergerakanProdukPickerSheet.show(
      context,
      selectedId: _selectedProduk?.id,
    );
    if (picked == null || !mounted) return;
    await _selectProduk(picked);
  }

  Future<void> _scanProduk() async {
    final sku = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Produk Pindah Display',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;

    final found = await context.read<PergerakanProvider>().findProdukBySku(sku);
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
      initialDate: _tanggalPindah,
      firstDate: DateTime(2020),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked != null) {
      setState(() => _tanggalPindah = picked);
    }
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
        SnackBar(
          content: Text(
            'Pilih kloter aktif yang belum kedaluwarsa terlebih dahulu.',
          ),
        ),
      );
      return;
    }
    if (_selectedKloter!.isExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Kloter yang sudah kedaluwarsa tidak boleh dipindahkan ke display.',
          ),
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final jumlah = int.parse(_jumlahController.text.trim());
    final provider = context.read<PergerakanProvider>();
    final result = await provider.submitPindah(
      PindahStokParams(
        idKloter: _selectedKloter!.id,
        jumlahPindah: jumlah,
        tanggalPindah: _tanggalPindah,
        letakRak: _letakRakController.text.trim().isEmpty
            ? null
            : _letakRakController.text.trim(),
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
            provider.submitError ?? 'Gagal memindahkan stok ke display.',
          ),
        ),
      );
      return;
    }

    _jumlahController.clear();
    _letakRakController.clear();
    _catatanController.clear();

    final nextSelectable = provider.kloterList.cast<KloterGudang?>().firstWhere(
      (k) => k != null && k.id == result.idKloter && k.dapatDipindahkan,
      orElse: () => provider.kloterList.cast<KloterGudang?>().firstWhere(
        (k) => k != null && k.dapatDipindahkan,
        orElse: () => null,
      ),
    );
    setState(() => _selectedKloter = nextSelectable);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Berhasil dipindahkan ke Display. Sisa gudang: ${result.stokGudang}, display: ${result.stokDisplay}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PergerakanProvider>();
    final recommendedId = provider.recommendedFefoKloterId;
    final stokGudangTersedia = _selectedKloter?.stokGudang ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pindah Gudang ke Display'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Pindah Display'),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pilih Kloter Gudang (Urutan FEFO)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Kloter dengan ED terdekat yang masih aktif diprioritaskan. Kloter kedaluwarsa otomatis diblokir.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                SizedBox(height: 10),
                if (_selectedProduk == null)
                  _InfoBox(
                    message:
                        'Pilih produk terlebih dahulu untuk memuat kloter stok gudang.',
                  )
                else if (provider.isLoadingKloter)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.kloterError != null)
                  _InfoBox(message: provider.kloterError!)
                else if (provider.kloterList.isEmpty)
                  _InfoBox(
                    message:
                        'Tidak ada kloter dengan stok gudang tersedia untuk produk ini.',
                  )
                else
                  Column(
                    children: provider.kloterList.map((kloter) {
                      final isExpired = kloter.isExpired;
                      final isRecommended = kloter.id == recommendedId;
                      final isSelected = _selectedKloter?.id == kloter.id;
                      final sisaHari = AppFormatters.sisaHari(
                        kloter.tanggalKedaluwarsa,
                      );

                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: isExpired
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${kloter.namaKloter} sudah kedaluwarsa dan tidak dapat dipindahkan ke display.',
                                      ),
                                    ),
                                  );
                                }
                              : () => setState(() => _selectedKloter = kloter),
                          borderRadius: BorderRadius.circular(12),
                          child: Opacity(
                            opacity: isExpired ? 0.62 : 1,
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isExpired
                                    ? AppColors.dangerBg.withValues(alpha: 0.35)
                                    : isSelected
                                    ? AppColors.primarySoft
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isExpired
                                      ? AppColors.dangerText.withValues(
                                          alpha: 0.35,
                                        )
                                      : isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isExpired
                                            ? Icons.block_rounded
                                            : isSelected
                                            ? Icons
                                                  .radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        size: 20,
                                        color: isExpired
                                            ? AppColors.dangerText
                                            : isSelected
                                            ? AppColors.primary
                                            : AppColors.textMuted,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          kloter.namaKloter,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (isExpired)
                                        StatusBadge(
                                          label: 'Kedaluwarsa',
                                          variant: StatusBadgeVariant.danger,
                                          icon: Icons.warning_amber_rounded,
                                        )
                                      else if (isRecommended)
                                        StatusBadge(
                                          label: 'Rekomendasi FEFO',
                                          variant: StatusBadgeVariant.purple,
                                        )
                                      else if (kloter.isNearExpired)
                                        StatusBadge(
                                          label: '$sisaHari hari lagi',
                                          variant: StatusBadgeVariant.warning,
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Padding(
                                    padding: EdgeInsets.only(left: 28),
                                    child: Text(
                                      'ED ${AppFormatters.formatTanggal(kloter.tanggalKedaluwarsa)} • Gudang: ${kloter.stokGudang} | Display: ${kloter.stokDisplay}${kloter.lokasiRak != null && kloter.lokasiRak!.isNotEmpty ? ' • ${kloter.lokasiRak}' : ''}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  if (isExpired)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 28,
                                        top: 4,
                                      ),
                                      child: Text(
                                        'Diblokir otomatis — tidak boleh dipindah ke rak display.',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.dangerText,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Jumlah Dipindahkan',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_selectedKloter != null)
                      Text(
                        'Stok Gudang: $stokGudangTersedia ${_selectedProduk?.satuan ?? 'pcs'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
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
                    hintText: 'Masukkan jumlah pindah (contoh: 5)',
                    suffixText: _selectedProduk?.satuan ?? 'pcs',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Jumlah pindah wajib lebih dari 0.';
                    }
                    if (_selectedKloter != null &&
                        parsed > stokGudangTersedia) {
                      return 'Melebihi stok gudang tersedia ($stokGudangTersedia).';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Text(
                  'Tanggal Perpindahan',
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
                            AppFormatters.formatTanggalLengkap(_tanggalPindah),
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
                  'Letak Rak Display (Opsional)',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _letakRakController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Etalase Skincare B-02',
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
                    hintText: 'Contoh: Restock rak depan untuk promo akhir pekan',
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
                      : Icon(Icons.move_down_rounded),
                  label: Text(
                    provider.isSubmitting
                        ? 'Memindahkan...'
                        : 'Pindahkan ke Display',
                  ),
                ),
              ],
            ),
          ),
          RiwayatPergerakanTab(filterSku: _selectedProduk?.sku),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.message});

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
