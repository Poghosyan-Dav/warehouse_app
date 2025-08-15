import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warehouse_app/core/services/location_service.dart';

import '../features/warehouses/data/datasourse/warehouse_remote_data_source.dart';
import '../features/warehouses/data/repositories/warehouse_repository_impl.dart';
import '../features/warehouses/domain/respositories/warehouse_repository.dart';
import '../features/warehouses/domain/usecase/get_warehouse_map.dart';
import '../features/warehouses/domain/usecase/get_warehouses.dart';

import 'network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await _initCore();
  _initWarehouseFeature();
}

Future<void> _initCore() async {
  sl.registerSingleton(await SharedPreferences.getInstance());
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => Connectivity());

  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => LocationService());
}

void _initWarehouseFeature() {
  sl.registerLazySingleton<WarehouseRemoteDataSource>(
        () => WarehouseRemoteDataSourceImpl(
      client: sl(),
      baseUrl: 'https://api.justtracking.net',
    ),
  );

  sl.registerLazySingleton<WarehouseRepository>(
        () => WarehouseRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetWarehouses(sl()));
  sl.registerLazySingleton(() => GetWarehouseMap(sl()));
}

