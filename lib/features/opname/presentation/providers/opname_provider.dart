import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/opname_kloter_option.dart';
import '../../domain/entities/opname_record.dart';
import '../../domain/entities/simpan_opname_params.dart';
import '../../domain/usecases/get_kloter_opname_options.dart';
import '../../domain/usecases/get_riwayat_opname.dart';
import '../../domain/usecases/simpan_opname.dart';

class OpnameProvider extends ChangeNotifier {
  OpnameProvider({
    required this._getRiwayatOpname,
    required this._getKloterOptions,
    required this._simpanOpname,
  });

  final GetRiwayatOpname _getRiwayatOpname;
  final GetKloterOpnameOptions _getKloterOptions;
  final SimpanOpname _simpanOpname;

  List<OpnameRecord> _records = const [];
  List<OpnameKloterOption> _kloterOptions = const [];
  String _selectedStatus = 'semua';
  bool _isLoading = false;
  bool _isLoadingOptions = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<OpnameRecord> get records => _records;
  List<OpnameKloterOption> get kloterOptions => _kloterOptions;
  String get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  bool get isLoadingOptions => _isLoadingOptions;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadRiwayat({String? status}) async {
    if (status != null) {
      _selectedStatus = status;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _records = await _getRiwayatOpname(_selectedStatus);
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadKloterOptions({String? query}) async {
    _isLoadingOptions = true;
    notifyListeners();

    try {
      _kloterOptions = await _getKloterOptions(query);
    } on Failure catch (f) {
      _errorMessage = f.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  Future<bool> submitOpname(SimpanOpnameParams params) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _simpanOpname(params);
      await loadRiwayat();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
