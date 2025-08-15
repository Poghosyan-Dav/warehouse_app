import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'core/injection_container.dart';
import 'core/network/network_info.dart';
import 'core/services/location_service.dart';
import 'features/warehouses/data/models/warehouse_filter_model.dart';
import 'features/warehouses/domain/respositories/warehouse_repository.dart';
import 'features/warehouses/domain/usecase/get_warehouse_map.dart';
import 'features/warehouses/domain/usecase/get_warehouses.dart';
import 'features/warehouses/presentation/bloc/warehouse_bloc.dart';
import 'features/warehouses/presentation/pages/warehouses_page.dart';
import 'features/warehouses/presentation/widgets/location_button.dart';
import 'features/warehouses/presentation/widgets/warehouse_map.dart.dart';

class WarehouseApp extends StatelessWidget {
  const WarehouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => sl<NetworkInfo>()),
        Provider(create: (_) => sl<LocationService>()),
        Provider(create: (_) => sl<WarehouseRepository>()),
      ],
      child: BlocProvider(
        create: (context) => WarehouseBloc(
          getWarehouses: sl<GetWarehouses>(),
          getWarehouseMap: sl<GetWarehouseMap>(),
          locationService: context.read<LocationService>(),
          networkInfo: context.read<NetworkInfo>(),
        )..add(LoadWarehouses(
          filter: WarehouseFilter.initial(),
          page: 1,
        )),
        child: MaterialApp(
          title: 'Warehouse App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          home: const WarehousesPage(),

        ),
      ),
    );
  }
}
