import '../../../../core/usecases/usecase.dart';
import '../entities/barang_params.dart';
import '../repositories/barang_repository.dart';

class CheckSkuExists implements UseCase<bool, CheckSkuParams> {
  CheckSkuExists(this._repository);

  final BarangRepository _repository;

  @override
  Future<bool> call(CheckSkuParams params) {
    return _repository.isSkuExists(params.sku, excludeId: params.excludeId);
  }
}
