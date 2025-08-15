import 'package:dartz/dartz.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:warehouse_app/core/network/network_info.dart';
import 'package:warehouse_app/features/warehouses/data/models/warehouse_map_marker.dart';
import 'package:warehouse_app/features/warehouses/data/models/warehouse_model.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/exeptions/exeptions.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../../domain/respositories/warehouse_repository.dart';
import '../datasourse/warehouse_remote_data_source.dart';
import '../models/warehouse_filter_model.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final WarehouseRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  WarehouseRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Warehouse>>> getWarehouses({
    required WarehouseFilter filter,
    required int page,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final warehouses = await remoteDataSource.getWarehouses(filter, page);
      return Right(warehouses);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<WarehouseMapMarkerModel>>> getWarehouseMap({
    required WarehouseFilter filter,
    required LatLngBounds bounds,
    required double zoom,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final markers = await remoteDataSource.getWarehouseMap(
        bounds: bounds,
        zoom: zoom,
        filter: filter,
      );
      return Right(markers);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } on FormatException catch (e) {
      return Left(UnknownFailure(message: 'Data format error: ${e.message}'));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}