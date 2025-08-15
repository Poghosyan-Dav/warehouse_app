// get_warehouses.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/exeptions/exeptions.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/models/warehouse_filter_model.dart';
import '../entites/warehouse_entity.dart';
import '../respositories/warehouse_repository.dart';

class GetWarehouses implements UseCase<List<Warehouse>, WarehousesParams> {
  final WarehouseRepository repository;

  const GetWarehouses(this.repository);

  @override
  Future<Either<Failure, List<Warehouse>>> call(WarehousesParams params) async {
    try {
      final result = await repository.getWarehouses(
        filter: params.filter,
        page: params.page,
      );
      return result;
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException {
      return Left(NetworkFailure());
    }  catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}

class WarehousesParams {
  final WarehouseFilter filter;
  final int page;

  const WarehousesParams({
    required this.filter,
    required this.page,
  });
}