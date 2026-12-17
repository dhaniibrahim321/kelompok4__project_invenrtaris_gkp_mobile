import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../scanner/presentation/pages/barcode_scanner_page.dart';
import '../../domain/entities/barang.dart';
import '../../domain/entities/barang_params.dart';
import '../providers/barang_provider.dart';

class BarangFormPage extends StatefulWidget {
  const BarangFormPage({super.key, this.barang});

  final Barang? barang;

  @override
  State<BarangFormPage> createState() => _BarangFormPageState();
}

class _BarangFormPageState extends State<BarangFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _skuController;
  late final TextEditingController _namaController;
  late final TextEditingController _brandController;
  late final TextEditingController _varianController;
  late final TextEditingController _kategoriController;
  late final TextEditingController _satuanController;
  late final TextEditingController _stokMinController;

  String? _existingFotoUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  String? _skuWarning;
  bool _isCheckingSku = false;

  static const _kategoriSuggestions = <String>[
    'Skincare',
    'Makeup',
    'Parfum',
    'Haircare',
    'Bodycare',
    'Umum',
  ];

  bool get _isEdit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _skuController = TextEditingController(text: b?.sku ?? '');
    _namaController = TextEditingController(text: b?.namaBarang ?? '');
    _brandController = TextEditingController(text: b?.brand ?? '');
    _varianController = TextEditingController(text: b?.varian ?? '');
    _kategoriController = TextEditingController(text: b?.kategori ?? 'Skincare');
    _satuanController = TextEditingController(text: b?.satuan ?? 'pcs');
    _stokMinController = TextEditingController(
      text: (b?.stokMinimum ?? 10).toString(),
    );
    _existingFotoUrl = b?.fotoUrl;
  }

  @override
  void dispose() {
    _skuController.dispose();
    _namaController.dispose();
    _brandController.dispose();
    _varianController.dispose();
    _kategoriController.dispose();
    _satuanController.dispose();
    _stokMinController.dispose();
    super.dispose();
  }

  Future<void> _scanSku() async {
    final code = await BarcodeScannerPage.scan(
      context,
      title: 'Scan Barcode SKU',
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    _skuController.text = code.trim();
    await _checkSkuDuplicate();
  }

  Future<void> _checkSkuDuplicate() async {
    final sku = _skuController.text.trim();
    if (sku.isEmpty) {
      setState(() => _skuWarning = null);
      return;
    }

    setState(() => _isCheckingSku = true);
    final exists = await context.read<BarangProvider>().checkSkuDuplicate(
      sku,
      excludeId: widget.barang?.id,
    );
    if (!mounted) return;
    setState(() {
      _isCheckingSku = false;
      _skuWarning = exists ? 'SKU "$sku" sudah terdaftar pada produk lain.' : null;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        imageQuality: 80,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImageName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library_outlined),
                title: Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt_outlined),
                title: Text('Ambil Foto Kamera'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_pickedImageBytes != null ||
                  (_existingFotoUrl != null && _existingFotoUrl!.isNotEmpty))
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.dangerText,
                  ),
                  title: Text(
                    'Hapus Foto',
                    style: TextStyle(color: AppColors.dangerText),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _pickedImageBytes = null;
                      _pickedImageName = null;
                      _existingFotoUrl = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BarangProvider>();
    String? fotoUrl = _existingFotoUrl;

    if (_pickedImageBytes != null && _pickedImageName != null) {
      final uploaded = await provider.uploadFoto(
        bytes: _pickedImageBytes!,
        fileName: _pickedImageName!,
      );
      if (!mounted) return;
      if (uploaded == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.actionError ?? 'Gagal mengunggah foto.'),
          ),
        );
        return;
      }
      fotoUrl = uploaded;
    }

    final stokMinimum = int.tryParse(_stokMinController.text.trim()) ?? 10;
    final bool ok;

    if (_isEdit) {
      ok = await provider.updateBarang(
        UpdateBarangParams(
          id: widget.barang!.id,
          sku: _skuController.text.trim(),
          namaBarang: _namaController.text.trim(),
          brand: _brandController.text.trim(),
          varian: _varianController.text.trim(),
          kategori: _kategoriController.text.trim(),
          satuan: _satuanController.text.trim(),
          stokMinimum: stokMinimum,
          fotoUrl: fotoUrl,
        ),
      );
    } else {
      ok = await provider.createBarang(
        CreateBarangParams(
          sku: _skuController.text.trim(),
          namaBarang: _namaController.text.trim(),
          brand: _brandController.text.trim(),
          varian: _varianController.text.trim(),
          kategori: _kategoriController.text.trim(),
          satuan: _satuanController.text.trim(),
          stokMinimum: stokMinimum,
          fotoUrl: fotoUrl,
        ),
      );
    }

    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.actionError ?? 'Gagal menyimpan data barang.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit
              ? 'Data barang berhasil diperbarui.'
              : 'Master barang baru berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmSoftDelete() async {
    final target = widget.barang;
    if (target == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Master Barang?'),
        content: Text(
          'Produk "${target.namaBarang}" akan dinonaktifkan (soft delete) tanpa menghilangkan histori stok.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerText,
            ),
            child: Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final provider = context.read<BarangProvider>();
    final ok = await provider.softDeleteBarang(target.id);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${target.namaBarang}" berhasil dihapus.')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.actionError ?? 'Gagal menghapus barang.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Master Barang' : 'Tambah Master Barang'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Center(
              child: InkWell(
                onTap: _showImageSourceSheet,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _pickedImageBytes != null
                      ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                      : (_existingFotoUrl != null &&
                            _existingFotoUrl!.isNotEmpty)
                      ? Image.network(
                          _existingFotoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _EmptyPhotoPlaceholder(),
                        )
                      : _EmptyPhotoPlaceholder(),
                ),
              ),
            ),
            SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: _showImageSourceSheet,
                child: Text(
                  _pickedImageBytes != null ||
                          (_existingFotoUrl != null &&
                              _existingFotoUrl!.isNotEmpty)
                      ? 'Ubah Foto Produk'
                      : 'Unggah Foto Produk (Opsional)',
                ),
              ),
            ),
            SizedBox(height: 12),
            Text(
              'SKU / Barcode',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skuController,
                    onChanged: (_) {
                      if (_skuWarning != null) {
                        setState(() => _skuWarning = null);
                      }
                    },
                    onEditingComplete: _checkSkuDuplicate,
                    decoration: InputDecoration(
                      hintText: 'Contoh: 8997014400099',
                      errorText: _skuWarning,
                      suffixIcon: _isCheckingSku
                          ? Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'SKU wajib diisi.';
                      }
                      if (_skuWarning != null) return _skuWarning;
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _scanSku,
                    icon: Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: Text('Scan'),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Nama Barang',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'Contoh: Hydrating Serum 30ml',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama barang wajib diisi.';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Brand',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _brandController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(hintText: 'Contoh: Wardah'),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Varian',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _varianController,
                        decoration: InputDecoration(hintText: 'Contoh: 30ml'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Kategori',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            TextFormField(
              controller: _kategoriController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(hintText: 'Contoh: Skincare'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Kategori wajib diisi.';
                }
                return null;
              },
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _kategoriSuggestions.map((label) {
                final selected =
                    _kategoriController.text.trim().toLowerCase() ==
                    label.toLowerCase();
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _kategoriController.text = label);
                  },
                  selectedColor: AppColors.primarySoft,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Satuan',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _satuanController,
                        decoration: InputDecoration(hintText: 'pcs / botol'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Satuan wajib diisi.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stok Minimum',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _stokMinController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(hintText: '10'),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Minimal 0.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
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
                  : Icon(Icons.save_outlined),
              label: Text(
                provider.isSubmitting
                    ? 'Menyimpan...'
                    : _isEdit
                    ? 'Simpan Perubahan'
                    : 'Simpan Barang Baru',
              ),
            ),
            if (_isEdit && isAdmin) ...[
              SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: provider.isSubmitting ? null : _confirmSoftDelete,
                icon: Icon(Icons.delete_outline_rounded),
                label: Text('Hapus Barang (Soft Delete)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.dangerText,
                  side: BorderSide(color: AppColors.dangerText),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyPhotoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          size: 28,
          color: AppColors.textMuted,
        ),
        SizedBox(height: 6),
        Text(
          'Foto Produk',
          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
