import '../../../../core/usecases/usecase.dart';
import '../entities/barang_params.dart';
import '../repositories/barang_repository.dart';

class UploadFotoProduk implements UseCase<String, UploadFotoParams> {
  UploadFotoProduk(this._repository);

  final BarangRepository _repository;

  @override
  Future<String> call(UploadFotoParams params) {
    return _repository.uploadFotoProduk(
      bytes: params.bytes,
      fileName: params.fileName,
    );
  }
}
