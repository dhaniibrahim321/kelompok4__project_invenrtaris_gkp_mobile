import '../../../../core/error/failures.dart';
import '../../domain/entities/opname_kloter_option.dart';
import '../../domain/entities/opname_record.dart';
import '../../domain/entities/simpan_opname_params.dart';
import '../../domain/repositories/opname_repository.dart';
import '../datasources/opname_remote_datasource.dart';

class OpnameRepositoryImpl implements OpnameRepository {
  const OpnameRepositoryImpl(this._remoteDataSource);

  final OpnameRemoteDataSource _remoteDataSource;

  @override
  Future<List<OpnameRecord>> getRiwayatOpname({String? status}) async {
    try {
      return await _remoteDataSource.getRiwayatOpname(status: status);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<List<OpnameKloterOption>> getKloterOptions({String? query}) async {
    try {
      return await _remoteDataSource.getKloterOptions(query: query);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }

  @override
  Future<void> simpanOpname(SimpanOpnameParams params) async {
    try {
      await _remoteDataSource.simpanOpname(params);
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
