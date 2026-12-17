import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/opname_kloter_option.dart';
import '../../domain/entities/simpan_opname_params.dart';
import '../providers/opname_provider.dart';

class OpnameFormPage extends StatefulWidget {
  const OpnameFormPage({super.key});

  @override
  State<OpnameFormPage> createState() => _OpnameFormPageState();
}

class _OpnameFormPageState extends State<OpnameFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _stokFisikController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime _tanggalOpname = DateTime.now();
  String _lokasi = 'display';
  bool _terapkanKeStok = true;
  OpnameKloterOption? _selectedKloter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OpnameProvider>().loadKloterOptions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _stokFisikController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalOpname,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _tanggalOpname = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedKloter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih produk & kloter terlebih dahulu.')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final stokFisik = int.parse(_stokFisikController.text.trim());
    final params = SimpanOpnameParams(
      idKloter: _selectedKloter!.idKloter,
      lokasi: _lokasi,
      tanggalOpname: _tanggalOpname,
      stokFisik: stokFisik,
      terapkanKeStok: _terapkanKeStok,
      catatan: _catatanController.text.trim().isEmpty
          ? null
          : _catatanController.text.trim(),
    );

    final provider = context.read<OpnameProvider>();
    final success = await provider.submitOpname(params);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stock opname berhasil disimpan.')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal menyimpan opname.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OpnameProvider>();
    final stokSistem = _selectedKloter?.stokByLokasi(_lokasi) ?? 0;
    final stokFisikParsed = int.tryParse(_stokFisikController.text.trim());
    final previewSelisih = (_selectedKloter != null && stokFisikParsed != null)
        ? SimpanOpnameParams.hitungSelisih(
            stokSistem: stokSistem,
            stokFisik: stokFisikParsed,
          )
        : null;
    final previewStatus = (_selectedKloter != null && stokFisikParsed != null)
        ? SimpanOpnameParams.tentukanStatus(
            stokSistem: stokSistem,
            stokFisik: stokFisikParsed,
          )
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Input Stock Opname')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '1. Tanggal & Lokasi Pengecekan',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(AppFormatters.formatTanggal(_tanggalOpname)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _lokasi,
                    decoration: const InputDecoration(labelText: 'Lokasi'),
                    items: const [
                      DropdownMenuItem(
                        value: 'display',
                        child: Text('Display'),
                      ),
                      DropdownMenuItem(
                        value: 'gudang',
                        child: Text('Gudang'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _lokasi = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              '2. Pilih Produk & Kloter',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 10),
            SearchWithScanBar(
              controller: _searchController,
              hintText: 'Cari produk / kloter / scan SKU...',
              onChanged: (q) => provider.loadKloterOptions(query: q),
              onScanResult: (sku) => provider.loadKloterOptions(query: sku),
            ),
            const SizedBox(height: 10),
            if (provider.isLoadingOptions)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: LoadingView(message: 'Memuat daftar kloter...'),
              )
            else if (provider.kloterOptions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Tidak ada kloter yang cocok.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              DropdownButtonFormField<OpnameKloterOption>(
                initialValue: provider.kloterOptions.contains(_selectedKloter)
                    ? _selectedKloter
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Produk & Kloter',
                  hintText: 'Pilih kloter yang diperiksa',
                ),
                items: provider.kloterOptions
                    .map(
                      (k) => DropdownMenuItem(
                        value: k,
                        child: Text(
                          '${k.namaBarang} • ${k.namaKloter} (ED ${AppFormatters.formatTanggal(k.tanggalKedaluwarsa)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedKloter = val),
              ),
            const SizedBox(height: 20),
            const Text(
              '3. Hasil Perhitungan Fisik',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Stok Sistem',
                    ),
                    child: Text(
                      _selectedKloter == null ? '-' : '$stokSistem pcs',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stokFisikController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Stok Fisik',
                      suffixText: 'pcs',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Wajib diisi';
                      }
                      final parsed = int.tryParse(val.trim());
                      if (parsed == null || parsed < 0) {
                        return 'Minimal 0';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            if (previewSelisih != null && previewStatus != null) ...[
              const SizedBox(height: 12),
              Card(
                color: AppColors.primarySoft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Selisih:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${previewSelisih > 0 ? '+' : ''}$previewSelisih pcs',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge.fromOpnameStatus(previewStatus),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _terapkanKeStok,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Terapkan ke stok sistem',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: const Text(
                'Sinkronkan stok kloter dengan hasil stok fisik saat disimpan.',
                style: TextStyle(fontSize: 12),
              ),
              onChanged: (val) =>
                  setState(() => _terapkanKeStok = val ?? true),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _catatanController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Mis. kemasan penyok, selisih rak, dll.',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: provider.isSubmitting ? null : _submit,
              icon: provider.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                provider.isSubmitting ? 'Menyimpan...' : 'Simpan Stock Opname',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
