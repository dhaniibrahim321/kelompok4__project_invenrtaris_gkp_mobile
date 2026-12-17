import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/kloter_stok.dart';
import '../../domain/entities/stok_produk.dart';
import '../../domain/usecases/get_kloter_by_barang.dart';
import '../../domain/usecases/get_stok_produk_list.dart';

class StokProvider extends ChangeNotifier {
  StokProvider({
    required this._getStokProdukList,
    required this._getKloterByBarang,
  });

  final GetStokProdukList _getStokProdukList;
  final GetKloterByBarang _getKloterByBarang;

  List<StokProduk> _allProduk = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = 'semua';

  List<KloterStok> _kloterList = [];
  bool _isLoadingKloter = false;
  String? _kloterErrorMessage;

  List<StokProduk> get allProduk => _allProduk;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;

  List<KloterStok> get kloterList => _kloterList;
  bool get isLoadingKloter => _isLoadingKloter;
  String? get kloterErrorMessage => _kloterErrorMessage;

  int get totalProdukAktif => _allProduk.length;

  int get totalStokGudang =>
      _allProduk.fold(0, (sum, item) => sum + item.totalGudang);

  int get totalStokDisplay =>
      _allProduk.fold(0, (sum, item) => sum + item.totalDisplay);

  List<StokProduk> get filteredProduk {
    final keyword = _searchQuery.trim().toLowerCase();
    return _allProduk.where((item) {
      if (_selectedStatus != 'semua' &&
          item.statusStok.toLowerCase() != _selectedStatus) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return item.namaBarang.toLowerCase().contains(keyword) ||
          item.sku.toLowerCase().contains(keyword) ||
          item.brand.toLowerCase().contains(keyword) ||
          item.kategori.toLowerCase().contains(keyword);
    }).toList();
  }

  int countByStatus(String status) {
    if (status == 'semua') return _allProduk.length;
    return _allProduk
        .where((item) => item.statusStok.toLowerCase() == status)
        .length;
  }

  StokProduk? findProdukById(int idBarang) {
    for (final item in _allProduk) {
      if (item.idBarang == idBarang) return item;
    }
    return null;
  }

  Future<void> loadStok() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProduk = await _getStokProdukList(GetStokProdukParams());
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat data stok: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> loadKloterDetail(int idBarang) async {
    _isLoadingKloter = true;
    _kloterErrorMessage = null;
    notifyListeners();

    try {
      _kloterList = await _getKloterByBarang(idBarang);
    } on Failure catch (f) {
      _kloterErrorMessage = f.message;
    } catch (e) {
      _kloterErrorMessage = 'Gagal memuat kloter stok: $e';
    } finally {
      _isLoadingKloter = false;
      notifyListeners();
    }
  }
}
