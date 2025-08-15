import 'package:dartz/dartz.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:warehouse_app/core/errors/failures.dart';

import '../../data/models/warehouse_filter_model.dart';
import '../../data/models/warehouse_map_marker.dart';
import '../entites/warehouse_entity.dart';


abstract class WarehouseRepository {
  Future<Either<Failure, List<Warehouse>>> getWarehouses({
    required WarehouseFilter filter,
    required int page,
  });

  Future<Either<Failure, List<WarehouseMapMarkerModel>>> getWarehouseMap({
    required WarehouseFilter filter,
    required LatLngBounds bounds,
    required double zoom,
  });
  }