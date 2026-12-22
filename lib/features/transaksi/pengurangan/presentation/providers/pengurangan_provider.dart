import 'package:flutter/foundation.dart';

import '../../../../../core/error/failures.dart';
import '../../../../scanner/domain/usecases/find_barang_by_sku.dart';
import '../../domain/entities/kurangi_stok_params.dart';
import '../../domain/entities/pengurangan_kloter.dart';
import '../../domain/entities/pengurangan_log.dart';
import '../../domain/entities/pengurangan_produk.dart';
import '../../domain/usecases/get_pengurangan_barang_options.dart';
import '../../domain/usecases/get_pengurangan_kloter_by_barang.dart';
import '../../domain/usecases/get_riwayat_pengurangan.dart';
import '../../domain/usecases/kurangi_stok.dart';

class PenguranganProvider extends ChangeNotifier {
  PenguranganProvider({
    required this._getBarangOptions,
    required this._getKloterByBarang,
    required this._kurangiStok,
    required this._getRiwayatPengurangan,
    required this._findBarangBySku,
  });

  final GetPenguranganBarangOptions _getBarangOptions;
  final GetPenguranganKloterByBarang _getKloterByBarang;
  final KurangiStok _kurangiStok;
  final GetRiwayatPengurangan _getRiwayatPengurangan;
  final FindBarangBySku _findBarangBySku;

  List<PenguranganProduk> _produkOptions = [];
  bool _isLoadingProduk = false;
  String? _produkError;

  List<PenguranganKloter> _kloterList = [];
  bool _isLoadingKloter = false;
  String? _kloterError;

  List<PenguranganLog> _riwayatList = [];
  bool _isLoadingRiwayat = false;
  String? _riwayatError;
  String _filterAlasan = 'semua';

  bool _isSubmitting = false;
  String? _submitError;

  List<PenguranganProduk> get produkOptions => _produkOptions;
  bool get isLoadingProduk => _isLoadingProduk;
  String? get produkError => _produkError;

  List<PenguranganKloter> get kloterList => _kloterList;
  bool get isLoadingKloter => _isLoadingKloter;
  String? get kloterError => _kloterError;

  List<PenguranganLog> get riwayatList => _riwayatList;
  bool get isLoadingRiwayat => _isLoadingRiwayat;
  String? get riwayatError => _riwayatError;
  String get filterAlasan => _filterAlasan;

  bool get isSubmitting => _isSubmitting;
  String? get submitError => _submitError;

  Future<void> loadInitialData() async {
    await Future.wait([
      loadBarangOptions(),
      loadRiwayat(),
    ]);
  }

  Future<void> loadBarangOptions({String? query}) async {
    _isLoadingProduk = true;
    _produkError = null;
    notifyListeners();

    try {
      _produkOptions = await _getBarangOptions(query);
    } on Failure catch (f) {
      _produkError = f.message;
    } catch (e) {
      _produkError = 'Gagal memuat daftar produk: $e';
    } finally {
      _isLoadingProduk = false;
      notifyListeners();
    }
  }

  Future<void> loadKloterByBarang(int idBarang) async {
    _isLoadingKloter = true;
    _kloterError = null;
    notifyListeners();

    try {
      _kloterList = await _getKloterByBarang(idBarang);
    } on Failure catch (f) {
      _kloterError = f.message;
    } catch (e) {
      _kloterError = 'Gagal memuat daftar kloter: $e';
    } finally {
      _isLoadingKloter = false;
      notifyListeners();
    }
  }

  void clearKloterList() {
    _kloterList = [];
    _kloterError = null;
    notifyListeners();
  }

  Future<PenguranganProduk?> findProdukBySku(String sku) async {
    try {
      final scanned = await _findBarangBySku(sku);
      if (scanned == null) return null;

      for (final item in _produkOptions) {
        if (item.id == scanned.id) return item;
      }

      return PenguranganProduk(
        id: scanned.id,
        sku: scanned.sku,
        namaBarang: scanned.namaBarang,
        brand: scanned.brand,
        varian: scanned.varian,
        satuan: 'pcs',
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setFilterAlasan(String alasan) async {
    if (_filterAlasan == alasan) return;
    _filterAlasan = alasan;
    notifyListeners();
    await loadRiwayat();
  }

  Future<void> loadRiwayat({int limit = 50}) async {
    _isLoadingRiwayat = true;
    _riwayatError = null;
    notifyListeners();

    try {
      _riwayatList = await _getRiwayatPengurangan(
        GetRiwayatPenguranganParams(
          alasan: _filterAlasan == 'semua' ? null : _filterAlasan,
          limit: limit,
        ),
      );
    } on Failure catch (f) {
      _riwayatError = f.message;
    } catch (e) {
      _riwayatError = 'Gagal memuat riwayat pengurangan: $e';
    } finally {
      _isLoadingRiwayat = false;
      notifyListeners();
    }
  }

  Future<KurangiStokResult?> submitPengurangan(
    KurangiStokParams params, {
    required int idBarang,
  }) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final result = await _kurangiStok(params);
      await Future.wait([
        loadKloterByBarang(idBarang),
        loadRiwayat(),
      ]);
      return result;
    } on Failure catch (f) {
      _submitError = f.message;
      return null;
    } catch (e) {
      _submitError = 'Gagal menyimpan pengurangan stok: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
