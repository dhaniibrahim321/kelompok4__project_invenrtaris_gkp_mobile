import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/barang.dart';
import '../../domain/entities/barang_params.dart';
import '../../domain/usecases/check_sku_exists.dart';
import '../../domain/usecases/create_barang.dart';
import '../../domain/usecases/get_barang_list.dart';
import '../../domain/usecases/soft_delete_barang.dart';
import '../../domain/usecases/update_barang.dart';
import '../../domain/usecases/upload_foto_produk.dart';

class BarangProvider extends ChangeNotifier {
  BarangProvider({
    required this._getBarangList,
    required this._createBarang,
    required this._updateBarang,
    required this._softDeleteBarang,
    required this._checkSkuExists,
    required this._uploadFotoProduk,
  });

  final GetBarangList _getBarangList;
  final CreateBarang _createBarang;
  final UpdateBarang _updateBarang;
  final SoftDeleteBarang _softDeleteBarang;
  final CheckSkuExists _checkSkuExists;
  final UploadFotoProduk _uploadFotoProduk;

  List<Barang> _items = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _actionError;
  String _searchQuery = '';
  String _selectedKategori = 'Semua';

  List<Barang> get items => _items;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;
  String get searchQuery => _searchQuery;
  String get selectedKategori => _selectedKategori;

  List<String> get kategoriOptions {
    final set = <String>{'Semua'};
    for (final item in _items) {
      if (item.kategori.trim().isNotEmpty) {
        set.add(item.kategori.trim());
      }
    }
    return set.toList();
  }

  List<Barang> get filteredItems {
    final keyword = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      if (_selectedKategori != 'Semua' &&
          item.kategori.toLowerCase() != _selectedKategori.toLowerCase()) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return item.namaBarang.toLowerCase().contains(keyword) ||
          item.sku.toLowerCase().contains(keyword) ||
          item.brand.toLowerCase().contains(keyword) ||
          item.varian.toLowerCase().contains(keyword) ||
          item.kategori.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> loadBarangList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _getBarangList(null);
      if (!kategoriOptions.contains(_selectedKategori)) {
        _selectedKategori = 'Semua';
      }
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat data master barang: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedKategori(String kategori) {
    if (_selectedKategori == kategori) return;
    _selectedKategori = kategori;
    notifyListeners();
  }

  Future<bool> checkSkuDuplicate(String sku, {int? excludeId}) async {
    try {
      return await _checkSkuExists(
        CheckSkuParams(sku: sku, excludeId: excludeId),
      );
    } catch (_) {
      return false;
    }
  }

  Future<String?> uploadFoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _actionError = null;
    try {
      return await _uploadFotoProduk(
        UploadFotoParams(bytes: bytes, fileName: fileName),
      );
    } on Failure catch (f) {
      _actionError = f.message;
      notifyListeners();
      return null;
    } catch (e) {
      _actionError = 'Gagal mengunggah foto: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> createBarang(CreateBarangParams params) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final duplicate = await _checkSkuExists(
        CheckSkuParams(sku: params.sku),
      );
      if (duplicate) {
        _actionError = 'SKU "${params.sku.trim()}" sudah digunakan produk lain.';
        return false;
      }

      await _createBarang(params);
      await loadBarangList();
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (e) {
      _actionError = 'Gagal menambah barang: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateBarang(UpdateBarangParams params) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      final duplicate = await _checkSkuExists(
        CheckSkuParams(sku: params.sku, excludeId: params.id),
      );
      if (duplicate) {
        _actionError = 'SKU "${params.sku.trim()}" sudah digunakan produk lain.';
        return false;
      }

      await _updateBarang(params);
      await loadBarangList();
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (e) {
      _actionError = 'Gagal memperbarui barang: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> softDeleteBarang(int id) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();

    try {
      await _softDeleteBarang(id);
      _items = _items.where((item) => item.id != id).toList();
      return true;
    } on Failure catch (f) {
      _actionError = f.message;
      return false;
    } catch (e) {
      _actionError = 'Gagal menghapus barang: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
