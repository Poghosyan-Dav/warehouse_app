import 'package:equatable/equatable.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:warehouse_app/features/warehouses/data/models/warehouse_model.dart';

import '../../domain/entites/warehouse_entity.dart';

class WarehouseMapMarkerModel extends Equatable {
  final LatLng location;
  final bool isCluster;
  final int? count;
  final Warehouse? warehouse;
  final String? clusterId;
  final List<int>? warehouseIds;
  final LatLngBounds? bounds;
  const WarehouseMapMarkerModel( {
    required this.location,
    this.isCluster = false,
    this.count,
    this.warehouse,
    this.clusterId,
    this.bounds,
      this.warehouseIds,
  });

  factory WarehouseMapMarkerModel.fromJson(Map<String, dynamic> json, String mode) {
    if (mode == 'count') {
      return WarehouseMapMarkerModel(
        location: LatLng(
          json['latKey'] as double,
          json['lngKey'] as double,
        ),
        isCluster: true,
        count: json['count'] as int,

      );
    } else { // 'warehouses' mode
      return WarehouseMapMarkerModel(
        location: LatLng(
          (json['latitude'] as num).toDouble(),
          (json['longitude'] as num).toDouble(),
        ),
        isCluster: false,
        warehouse: WarehouseModel.fromJson(json),
      );
    }
  }


  bool get isSingleWarehouse => !isCluster && warehouse != null;

  @override
  List<Object?> get props => [location, isCluster, count, warehouse];
}