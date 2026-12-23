import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/core_widgets.dart';
import '../../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../../../stok/presentation/providers/stok_provider.dart';
import '../../domain/entities/barang_masuk_kloter.dart';
import '../../domain/entities/barang_masuk_params.dart';
import '../../domain/entities/barang_masuk_produk.dart';
import '../providers/barang_masuk_provider.dart';
import '../widgets/produk_picker_sheet.dart';
import '../widgets/riwayat_masuk_tab.dart';

enum _ModeKloter { baru, existing }

class BarangMasukPage extends StatefulWidget {
  const BarangMasukPage({super.key, this.initialProduk});

  final BarangMasukProduk? initialProduk;

  @override
  State<BarangMasukPage> createState() => _BarangMasukPageState();
}

class _BarangMasukPageState extends State<BarangMasukPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaKloterController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _lokasiRakController = TextEditingController();
  final _catatanController = TextEditingController();

  BarangMasukProduk? _selectedProduk;
  _ModeKloter _modeKloter = _ModeKloter.baru;
  int? _selectedKloterId;
  DateTime _tanggalMasuk = DateTime.now();
  DateTime? _tanggalKedaluwarsa;
  String? _formWarning;

  @override
  void initState() {
    super.initState();
    _selectedProduk = widget.initialProduk;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<BarangMasukProvider>();
      provider.loadInitial();
      if (_selectedProduk != null) {
        provider.loadKloterByBarang(_selectedProduk!.id);
      }
    });
  }

  @override
  void dispose() {
    _namaKloterController.dispose();
    _jumlahController.dispose();
    _lokasiRakController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _selectProduk(BarangMasukProduk produk) async {
    setState(() {
      _selectedProduk = produk;
      _selectedKloterId = null;
      _formWarning = null;
    });
    await context.read<BarangMasukProvider>().loadKloterByBarang(produk.id);
  }

  Future<void> _openProdukPicker() async {
    final picked = await ProdukPickerSheet.show(
      context,
      selectedId: _selectedProduk?.id,
    );
    if (picked == null || !mounted) return;
    await _selectProduk(picked);
  }

  Future<void> _scanProdukSku() async {
    final sku = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Barcode Barang Masuk',
    );
    if (sku == null || sku.trim().isEmpty || !mounted) return;

    final provider = context.read<BarangMasukProvider>();
    final produk = await provider.findProdukBySku(sku);
    if (!mounted) return;

    if (produk == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'SKU "$sku" belum terdaftar. Tambahkan dulu di menu Kelola Barang.',
          ),
        ),
      );
      return;
    }

    await _selectProduk(produk);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Produk dipilih: ${produk.namaBarang}')),
    );
  }

  Future<void> _pickTanggalMasuk() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalMasuk,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() {
      _tanggalMasuk = picked;
      _formWarning = null;
    });
  }

  Future<void> _pickTanggalKedaluwarsa() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final initial = _tanggalKedaluwarsa != null &&
            _tanggalKedaluwarsa!.isAfter(tomorrow)
        ? _tanggalKedaluwarsa!
        : DateTime(now.year, now.month + 6, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      _tanggalKedaluwarsa = picked;
      _formWarning = null;
    });
  }

  void _onSelectExistingKloter(int? kloterId, List<BarangMasukKloter> kloters) {
    setState(() {
      _selectedKloterId = kloterId;
      _formWarning = null;
    });
    if (kloterId == null) return;
    final found = kloters.where((k) => k.id == kloterId);
    if (found.isNotEmpty &&
        (found.first.lokasiRak?.isNotEmpty ?? false) &&
        _lokasiRakController.text.trim().isEmpty) {
      _lokasiRakController.text = found.first.lokasiRak!;
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _formWarning = null);

    if (_selectedProduk == null) {
      setState(() => _formWarning = 'Silakan pilih atau scan produk terlebih dahulu.');
      return;
    }

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tglMasukDate = DateTime(
      _tanggalMasuk.year,
      _tanggalMasuk.month,
      _tanggalMasuk.day,
    );

    if (tglMasukDate.isAfter(today)) {
      setState(() => _formWarning = 'Tanggal masuk tidak boleh melebihi hari ini.');
      return;
    }

    if (_modeKloter == _ModeKloter.baru) {
      if (_tanggalKedaluwarsa == null) {
        setState(() => _formWarning = 'Tanggal kedaluwarsa wajib dipilih untuk kloter baru.');
        return;
      }
      final edDate = DateTime(
        _tanggalKedaluwarsa!.year,
        _tanggalKedaluwarsa!.month,
        _tanggalKedaluwarsa!.day,
      );
      if (!edDate.isAfter(tglMasukDate) || !edDate.isAfter(today)) {
        setState(
          () => _formWarning =
              'Tanggal kedaluwarsa harus setelah tanggal masuk dan belum kedaluwarsa.',
        );
        return;
      }
    } else if (_selectedKloterId == null) {
      setState(() => _formWarning = 'Silakan pilih kloter existing tujuan.');
      return;
    }

    final jumlah = int.parse(_jumlahController.text.trim());
    final params = BarangMasukParams(
      idBarang: _selectedProduk!.id,
      jumlah: jumlah,
      tanggalMasuk: tglMasukDate,
      idKloter: _modeKloter == _ModeKloter.existing ? _selectedKloterId : null,
      namaKloter: _modeKloter == _ModeKloter.baru
          ? _namaKloterController.text
          : null,
      tanggalKedaluwarsa:
          _modeKloter == _ModeKloter.baru ? _tanggalKedaluwarsa : null,
      lokasiRak: _lokasiRakController.text,
      catatan: _catatanController.text,
    );

    final result = await context.read<BarangMasukProvider>().submit(params);
    if (!mounted || result == null) return;

    final satuan = _selectedProduk!.satuan;
    _jumlahController.clear();
    _namaKloterController.clear();
    _catatanController.clear();
    if (_modeKloter == _ModeKloter.baru) {
      setState(() => _tanggalKedaluwarsa = null);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '+$jumlah $satuan masuk ke ${result.namaKloter} (Stok gudang: ${result.stokGudang} $satuan).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangMasukProvider>();
    final kloterAktif = provider.kloterAktifOptions;
    final selectedKloterValid = kloterAktif.any((k) => k.id == _selectedKloterId)
        ? _selectedKloterId
        : null;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Barang Masuk Gudang'),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Catat Masuk'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_formWarning != null || provider.submitError != null) ...[
                      _ErrorAlert(
                        message: _formWarning ?? provider.submitError!,
                        onClose: () {
                          setState(() => _formWarning = null);
                          provider.clearSubmitError();
                        },
                      ),
                      SizedBox(height: 14),
                    ],
                    _SectionLabel('1. Pilih Produk'),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                          _selectedProduk!.subtitle,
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
                                    onPressed: provider.isSubmitting
                                        ? null
                                        : _openProdukPicker,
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
                                  onPressed: provider.isSubmitting
                                      ? null
                                      : _scanProdukSku,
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
                    SizedBox(height: 18),
                    _SectionLabel('2. Pengaturan Kloter'),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _modeKloter == _ModeKloter.baru
                              ? FilledButton.icon(
                                  onPressed: provider.isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _modeKloter = _ModeKloter.baru;
                                            _formWarning = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Kloter Baru'),
                                )
                              : OutlinedButton.icon(
                                  onPressed: provider.isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _modeKloter = _ModeKloter.baru;
                                            _formWarning = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Kloter Baru'),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _modeKloter == _ModeKloter.existing
                              ? FilledButton.icon(
                                  onPressed: provider.isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _modeKloter = _ModeKloter.existing;
                                            _formWarning = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.layers_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Kloter Existing'),
                                )
                              : OutlinedButton.icon(
                                  onPressed: provider.isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _modeKloter = _ModeKloter.existing;
                                            _formWarning = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.layers_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Kloter Existing'),
                                ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: _modeKloter == _ModeKloter.baru
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    controller: _namaKloterController,
                                    enabled: !provider.isSubmitting,
                                    decoration: InputDecoration(
                                      labelText: 'Nama Kloter (Opsional)',
                                      hintText:
                                          'Kosongkan untuk otomatis (Kloter 1, 2, ...)',
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  _DateFieldTile(
                                    label: 'Tanggal Kedaluwarsa *',
                                    valueText: _tanggalKedaluwarsa == null
                                        ? 'Pilih tanggal kedaluwarsa'
                                        : AppFormatters.formatTanggalLengkap(
                                            _tanggalKedaluwarsa!,
                                          ),
                                    isPlaceholder: _tanggalKedaluwarsa == null,
                                    icon: Icons.event_busy_outlined,
                                    onTap: provider.isSubmitting
                                        ? null
                                        : _pickTanggalKedaluwarsa,
                                  ),
                                ],
                              )
                            : _buildExistingKloterSection(
                                provider: provider,
                                kloterAktif: kloterAktif,
                                selectedKloterValid: selectedKloterValid,
                              ),
                      ),
                    ),
                    SizedBox(height: 18),
                    _SectionLabel('3. Detail Barang Masuk'),
                    SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _jumlahController,
                              enabled: !provider.isSubmitting,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                labelText: 'Jumlah Masuk *',
                                hintText: 'Masukkan jumlah barang',
                                suffixText: _selectedProduk?.satuan ?? 'pcs',
                              ),
                              validator: (value) {
                                final parsed = int.tryParse(value?.trim() ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Jumlah harus bilangan bulat lebih dari 0.';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 12),
                            _DateFieldTile(
                              label: 'Tanggal Masuk *',
                              valueText: AppFormatters.formatTanggalLengkap(
                                _tanggalMasuk,
                              ),
                              isPlaceholder: false,
                              icon: Icons.calendar_today_outlined,
                              onTap: provider.isSubmitting
                                  ? null
                                  : _pickTanggalMasuk,
                            ),
                            SizedBox(height: 12),
                            TextFormField(
                              controller: _lokasiRakController,
                              enabled: !provider.isSubmitting,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                labelText: 'Lokasi Rak Gudang (Opsional)',
                                hintText: 'Contoh: Rak A-01',
                              ),
                            ),
                            SizedBox(height: 12),
                            TextFormField(
                              controller: _catatanController,
                              enabled: !provider.isSubmitting,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Catatan (Opsional)',
                                hintText:
                                    'Contoh: Penerimaan distributor batch pagi',
                                alignLabelWithHint: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: provider.isSubmitting ? null : _submit,
                      icon: provider.isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(Icons.save_outlined, size: 19),
                      label: Text(
                        provider.isSubmitting
                            ? 'Menyimpan...'
                            : 'Simpan Barang Masuk',
                      ),
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            RiwayatMasukTab(filterSku: _selectedProduk?.sku),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingKloterSection({
    required BarangMasukProvider provider,
    required List<BarangMasukKloter> kloterAktif,
    required int? selectedKloterValid,
  }) {
    if (_selectedProduk == null) {
      return Text(
        'Pilih produk terlebih dahulu untuk melihat daftar kloter aktif.',
        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      );
    }

    if (provider.isLoadingKloter) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LoadingView(message: 'Memuat kloter aktif...'),
      );
    }

    if (provider.kloterError != null) {
      return ErrorState(
        message: provider.kloterError!,
        onRetry: () => provider.loadKloterByBarang(_selectedProduk!.id),
      );
    }

    if (kloterAktif.isEmpty) {
      return Text(
        'Belum ada kloter aktif yang layak edar untuk produk ini. Gunakan mode Kloter Baru.',
        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      );
    }

    return DropdownButtonFormField<int>(
      initialValue: selectedKloterValid,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Pilih Kloter Existing *',
      ),
      items: kloterAktif.map((kloter) {
        return DropdownMenuItem<int>(
          value: kloter.id,
          child: Text(
            '${kloter.namaKloter} • ED ${AppFormatters.formatTanggal(kloter.tanggalKedaluwarsa)} (Gudang: ${kloter.stokGudang})',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5),
          ),
        );
      }).toList(),
      onChanged: provider.isSubmitting
          ? null
          : (value) => _onSelectExistingKloter(value, kloterAktif),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.valueText,
    required this.isPlaceholder,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String valueText;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(icon, size: 19, color: AppColors.textMuted),
        ),
        child: Text(
          valueText,
          style: TextStyle(
            fontSize: 14,
            color: isPlaceholder ? AppColors.textMuted : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ErrorAlert extends StatelessWidget {
  const _ErrorAlert({required this.message, required this.onClose});

  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.dangerBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.dangerText,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.dangerText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.dangerText,
            ),
          ),
        ],
      ),
    );
  }
}
