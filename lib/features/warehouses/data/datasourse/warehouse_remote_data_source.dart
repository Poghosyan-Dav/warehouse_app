import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

import '../../../../core/exeptions/exeptions.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../models/warehouse_filter_model.dart';
import '../models/warehouse_map_marker.dart';
import '../models/warehouse_model.dart';

abstract class WarehouseRemoteDataSource {
  Future<List<Warehouse>> getWarehouses(WarehouseFilter filter, int page);
  Future<List<WarehouseMapMarkerModel>> getWarehouseMap({
    required WarehouseFilter filter,
    required LatLngBounds bounds,
    required double zoom,
  });
}

class WarehouseRemoteDataSourceImpl implements WarehouseRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  WarehouseRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
  });

  @override
  Future<List<Warehouse>> getWarehouses(
      WarehouseFilter filter,
      int page,
      ) async {
    final uri = Uri.parse('$baseUrl/trip/warehouses').replace(
      queryParameters: {
        ...filter.toMap(),
        'page': page.toString(),
      },
    );

    final response = await client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data']['items'] as Map<String, dynamic>;
      return (data['rows'] as List)
          .map((json) => WarehouseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw ServerException(
        message: 'Failed to load warehouses',
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<List<WarehouseMapMarkerModel>> getWarehouseMap({
    required WarehouseFilter filter,
    required LatLngBounds bounds,
    required double zoom,
  }) async {
    final uri = Uri.parse('$baseUrl/trip/warehouses/map').replace(
      queryParameters: {
        ...filter.toMap(),
        'latMin': bounds.southWest.latitude.toString(),
        'latMax': bounds.northEast.latitude.toString(),
        'lngMin': bounds.southWest.longitude.toString(),
        'lngMax': bounds.northEast.longitude.toString(),
        'zoom': zoom.toString(),
      },
    );

    final response = await client.get(uri);

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body)['data'] as Map<String, dynamic>;
      final result = responseData['result'] as Map<String, dynamic>;
      final mode = result['mode'] as String;
      final data = result['data'] as List;

      return data.map((json) {
        return WarehouseMapMarkerModel.fromJson(
          json as Map<String, dynamic>,
          mode,
        );
      }).toList();
    } else {
      throw ServerException(
        message: 'Failed to load warehouse map',
        statusCode: response.statusCode,
      );
    }
  }
}