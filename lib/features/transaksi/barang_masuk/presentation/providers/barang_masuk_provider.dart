import 'package:flutter/foundation.dart';

import '../../../../../core/error/failures.dart';
import '../../../../scanner/domain/usecases/find_barang_by_sku.dart';
import '../../domain/entities/barang_masuk_kloter.dart';
import '../../domain/entities/barang_masuk_log.dart';
import '../../domain/entities/barang_masuk_params.dart';
import '../../domain/entities/barang_masuk_produk.dart';
import '../../domain/usecases/catat_barang_masuk.dart';
import '../../domain/usecases/get_barang_options.dart';
import '../../domain/usecases/get_kloter_by_barang.dart';
import '../../domain/usecases/get_riwayat_barang_masuk.dart';

class BarangMasukProvider extends ChangeNotifier {
  BarangMasukProvider({
    required this._getBarangOptions,
    required this._getKloterByBarang,
    required this._catatBarangMasuk,
    required this._getRiwayatBarangMasuk,
    required this._findBarangBySku,
  });

  final GetBarangOptions _getBarangOptions;
  final GetKloterByBarang _getKloterByBarang;
  final CatatBarangMasuk _catatBarangMasuk;
  final GetRiwayatBarangMasuk _getRiwayatBarangMasuk;
  final FindBarangBySku _findBarangBySku;

  bool _disposed = false;

  List<BarangMasukProduk> _barangOptions = [];
  List<BarangMasukKloter> _kloterOptions = [];
  List<BarangMasukLog> _riwayat = [];

  bool _isLoadingBarang = false;
  bool _isLoadingKloter = false;
  bool _isLoadingRiwayat = false;
  bool _isSubmitting = false;

  String? _barangError;
  String? _kloterError;
  String? _riwayatError;
  String? _submitError;

  List<BarangMasukProduk> get barangOptions => _barangOptions;
  List<BarangMasukKloter> get kloterOptions => _kloterOptions;
  List<BarangMasukKloter> get kloterAktifOptions =>
      _kloterOptions.where((k) => !k.isExpired).toList();
  List<BarangMasukLog> get riwayat => _riwayat;

  bool get isLoadingBarang => _isLoadingBarang;
  bool get isLoadingKloter => _isLoadingKloter;
  bool get isLoadingRiwayat => _isLoadingRiwayat;
  bool get isSubmitting => _isSubmitting;

  String? get barangError => _barangError;
  String? get kloterError => _kloterError;
  String? get riwayatError => _riwayatError;
  String? get submitError => _submitError;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> loadInitial() async {
    await Future.wait([
      loadBarangOptions(),
      loadRiwayat(),
    ]);
  }

  Future<void> loadBarangOptions({String? query}) async {
    _isLoadingBarang = true;
    _barangError = null;
    _safeNotify();

    try {
      _barangOptions = await _getBarangOptions(query);
    } on Failure catch (e) {
      _barangError = e.message;
    } catch (e) {
      _barangError = e.toString();
    } finally {
      _isLoadingBarang = false;
      _safeNotify();
    }
  }

  Future<BarangMasukProduk?> findProdukBySku(String sku) async {
    _submitError = null;
    _safeNotify();

    try {
      final scanned = await _findBarangBySku(sku);
      if (scanned == null) return null;

      final existing = _barangOptions.where((b) => b.id == scanned.id);
      if (existing.isNotEmpty) {
        return existing.first;
      }

      final produk = BarangMasukProduk(
        id: scanned.id,
        sku: scanned.sku,
        namaBarang: scanned.namaBarang,
        brand: scanned.brand,
        varian: scanned.varian,
        satuan: 'pcs',
      );
      _barangOptions = [produk, ..._barangOptions];
      _safeNotify();
      return produk;
    } on Failure catch (e) {
      _submitError = e.message;
      _safeNotify();
      return null;
    } catch (e) {
      _submitError = e.toString();
      _safeNotify();
      return null;
    }
  }

  Future<void> loadKloterByBarang(int idBarang) async {
    _isLoadingKloter = true;
    _kloterError = null;
    _kloterOptions = [];
    _safeNotify();

    try {
      _kloterOptions = await _getKloterByBarang(idBarang);
    } on Failure catch (e) {
      _kloterError = e.message;
    } catch (e) {
      _kloterError = e.toString();
    } finally {
      _isLoadingKloter = false;
      _safeNotify();
    }
  }

  void clearKloter() {
    _kloterOptions = [];
    _kloterError = null;
    _safeNotify();
  }

  Future<void> loadRiwayat({int limit = 50}) async {
    _isLoadingRiwayat = true;
    _riwayatError = null;
    _safeNotify();

    try {
      _riwayat = await _getRiwayatBarangMasuk(limit);
    } on Failure catch (e) {
      _riwayatError = e.message;
    } catch (e) {
      _riwayatError = e.toString();
    } finally {
      _isLoadingRiwayat = false;
      _safeNotify();
    }
  }

  Future<BarangMasukResult?> submit(BarangMasukParams params) async {
    _isSubmitting = true;
    _submitError = null;
    _safeNotify();

    try {
      final result = await _catatBarangMasuk(params);
      await Future.wait([
        loadKloterByBarang(params.idBarang),
        loadRiwayat(),
      ]);
      return result;
    } on Failure catch (e) {
      _submitError = e.message;
      return null;
    } catch (e) {
      _submitError = e.toString();
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  void clearSubmitError() {
    if (_submitError == null) return;
    _submitError = null;
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
