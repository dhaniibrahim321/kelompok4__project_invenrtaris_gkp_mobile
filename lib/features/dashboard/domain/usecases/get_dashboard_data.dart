import '../../../../core/usecases/usecase.dart';
import '../entities/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardData implements UseCase<DashboardData, NoParams> {
  const GetDashboardData(this._repository);

  final DashboardRepository _repository;

  @override
  Future<DashboardData> call(NoParams params) {
    return _repository.getDashboardData();
  }
}
