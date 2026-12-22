import 'package:flutter/foundation.dart';

import '../../../../../core/error/failures.dart';
import '../../../../scanner/domain/usecases/find_barang_by_sku.dart';
import '../../domain/entities/kloter_gudang.dart';
import '../../domain/entities/pergerakan_log.dart';
import '../../domain/entities/pergerakan_produk.dart';
import '../../domain/entities/pindah_stok_params.dart';
import '../../domain/usecases/get_kloter_gudang_fefo.dart';
import '../../domain/usecases/get_pergerakan_barang_options.dart';
import '../../domain/usecases/get_riwayat_pergerakan.dart';
import '../../domain/usecases/pindah_gudang_ke_display.dart';

class PergerakanProvider extends ChangeNotifier {
  PergerakanProvider({
    required this._getBarangOptions,
    required this._getKloterGudangFefo,
    required this._pindahGudangKeDisplay,
    required this._getRiwayatPergerakan,
    required this._findBarangBySku,
  });

  final GetPergerakanBarangOptions _getBarangOptions;
  final GetKloterGudangFefo _getKloterGudangFefo;
  final PindahGudangKeDisplay _pindahGudangKeDisplay;
  final GetRiwayatPergerakan _getRiwayatPergerakan;
  final FindBarangBySku _findBarangBySku;

  List<PergerakanProduk> _produkOptions = [];
  bool _isLoadingProduk = false;
  String? _produkError;

  List<KloterGudang> _kloterList = [];
  bool _isLoadingKloter = false;
  String? _kloterError;

  List<PergerakanLog> _riwayatList = [];
  bool _isLoadingRiwayat = false;
  String? _riwayatError;

  bool _isSubmitting = false;
  String? _submitError;

  List<PergerakanProduk> get produkOptions => _produkOptions;
  bool get isLoadingProduk => _isLoadingProduk;
  String? get produkError => _produkError;

  List<KloterGudang> get kloterList => _kloterList;
  bool get isLoadingKloter => _isLoadingKloter;
  String? get kloterError => _kloterError;

  List<PergerakanLog> get riwayatList => _riwayatList;
  bool get isLoadingRiwayat => _isLoadingRiwayat;
  String? get riwayatError => _riwayatError;

  bool get isSubmitting => _isSubmitting;
  String? get submitError => _submitError;

  int? get recommendedFefoKloterId {
    for (final kloter in _kloterList) {
      if (kloter.dapatDipindahkan) return kloter.id;
    }
    return null;
  }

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

  Future<void> loadKloterGudang(int idBarang) async {
    _isLoadingKloter = true;
    _kloterError = null;
    notifyListeners();

    try {
      _kloterList = await _getKloterGudangFefo(idBarang);
    } on Failure catch (f) {
      _kloterError = f.message;
    } catch (e) {
      _kloterError = 'Gagal memuat kloter gudang: $e';
    } finally {
      _isLoadingKloter = false;
      notifyListeners();
    }
  }

  Future<PergerakanProduk?> findProdukBySku(String sku) async {
    try {
      final scanned = await _findBarangBySku(sku);
      if (scanned == null) return null;

      for (final item in _produkOptions) {
        if (item.id == scanned.id) return item;
      }

      return PergerakanProduk(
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

  Future<void> loadRiwayat({int limit = 50}) async {
    _isLoadingRiwayat = true;
    _riwayatError = null;
    notifyListeners();

    try {
      _riwayatList = await _getRiwayatPergerakan(limit);
    } on Failure catch (f) {
      _riwayatError = f.message;
    } catch (e) {
      _riwayatError = 'Gagal memuat riwayat perpindahan: $e';
    } finally {
      _isLoadingRiwayat = false;
      notifyListeners();
    }
  }

  Future<PindahStokResult?> submitPindah(
    PindahStokParams params, {
    required int idBarang,
  }) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final result = await _pindahGudangKeDisplay(params);
      await Future.wait([
        loadKloterGudang(idBarang),
        loadRiwayat(),
      ]);
      return result;
    } on Failure catch (f) {
      _submitError = f.message;
      return null;
    } catch (e) {
      _submitError = 'Gagal memindahkan stok: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
