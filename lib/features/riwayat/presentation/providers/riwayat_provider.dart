import 'package:flutter/material.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/riwayat_aktivitas.dart';
import '../../domain/usecases/get_riwayat_aktivitas.dart';

class RiwayatProvider extends ChangeNotifier {
  RiwayatProvider({required this._getRiwayatAktivitas});

  final GetRiwayatAktivitas _getRiwayatAktivitas;

  List<RiwayatAktivitas> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedJenis = 'semua';
  String _searchQuery = '';
  DateTimeRange? _dateRange;

  List<RiwayatAktivitas> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedJenis => _selectedJenis;
  String get searchQuery => _searchQuery;
  DateTimeRange? get dateRange => _dateRange;

  Future<void> loadRiwayat({int limit = 100}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _getRiwayatAktivitas(
        GetRiwayatAktivitasParams(
          jenis: _selectedJenis == 'semua' ? null : _selectedJenis,
          query: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
          startDate: _dateRange?.start,
          endDate: _dateRange?.end,
          limit: limit,
        ),
      );
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat aktivitas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setJenis(String jenis) async {
    if (_selectedJenis == jenis) return;
    _selectedJenis = jenis;
    notifyListeners();
    await loadRiwayat();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    notifyListeners();
    await loadRiwayat();
  }

  Future<void> setDateRange(DateTimeRange? range) async {
    _dateRange = range;
    notifyListeners();
    await loadRiwayat();
  }

  Future<void> resetFilters() async {
    _selectedJenis = 'semua';
    _searchQuery = '';
    _dateRange = null;
    notifyListeners();
    await loadRiwayat();
  }
}
