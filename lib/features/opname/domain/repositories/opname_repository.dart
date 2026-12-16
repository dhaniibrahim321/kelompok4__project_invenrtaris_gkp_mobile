import '../entities/opname_kloter_option.dart';
import '../entities/opname_record.dart';
import '../entities/simpan_opname_params.dart';

abstract class OpnameRepository {
  Future<List<OpnameRecord>> getRiwayatOpname({String? status});
  Future<List<OpnameKloterOption>> getKloterOptions({String? query});
  Future<void> simpanOpname(SimpanOpnameParams params);
}
