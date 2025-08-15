// get_warehouse_map.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/exeptions/exeptions.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/models/warehouse_filter_model.dart';
import '../../data/models/warehouse_map_marker.dart';
import '../respositories/warehouse_repository.dart';

class GetWarehouseMap implements UseCase<List<WarehouseMapMarkerModel>, MapParams> {
  final WarehouseRepository repository;

  const GetWarehouseMap(this.repository);

  @override
  Future<Either<Failure, List<WarehouseMapMarkerModel>>> call(MapParams params) async {
    try {
      final result = await repository.getWarehouseMap(
        filter: params.filter,
        bounds: params.bounds,
        zoom: params.zoom,
      );
      return result;
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException {
      return Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}

class MapParams {
  final WarehouseFilter filter;
  final LatLngBounds bounds;
  final double zoom;

  const MapParams({
    required this.filter,
    required this.bounds,
    required this.zoom,
  });
}