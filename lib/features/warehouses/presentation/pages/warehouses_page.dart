import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warehouse_app/features/warehouses/presentation/bloc/warehouse_bloc.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/location_button.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/warehouse_filter_button.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/warehouse_list.dart';

import '../../data/models/warehouse_filter_model.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../widgets/warehouse_details.dart';
import '../widgets/warehouse_map.dart.dart';

class WarehousesPage extends StatefulWidget {
  const WarehousesPage({super.key});

  @override
  State<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends State<WarehousesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<WarehouseBloc>().add(LoadWarehouses(
      filter: WarehouseFilter.initial(),
      page: 1,
    ));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warehouses'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'List'),
            Tab(icon: Icon(Icons.map), text: 'Map'),
          ],
        ),
        actions: [
          const WarehouseFilterButton(),
          const SizedBox(width: 8),
           LocationButton(onLocationFound: (position ) {
             if (_tabController.index != 1) {
               _tabController.animateTo(1);
             }
             context.read<WarehouseBloc>().add(CenterToPosition(position));
           },
           ),
          const SizedBox(width: 8),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          BlocBuilder<WarehouseBloc, WarehouseState>(
            builder: (context, state) {
              return WarehouseList(
                warehouses: state.warehouses,
                hasReachedMax: state.hasReachedMax,
                isLoading: state.listStatus == WarehouseListStatus.loading,
                isRefreshing: state.isRefreshing,
                onLoadMore: () {
                  if (state.listStatus != WarehouseListStatus.loading &&
                      !state.hasReachedMax) {
                    context.read<WarehouseBloc>().add(LoadWarehouses(
                      filter: state.currentFilter ?? WarehouseFilter.initial(),
                      page: state.currentPage + 1,
                    ));
                  }
                },
                onItemTap: (warehouse) {
                  context.read<WarehouseBloc>().add(
                    ShowWarehouseDetails(warehouse: warehouse),
                  );
               
                  _showWarehouseDetails(context, warehouse);
                },
                onRefresh: () {
                  context.read<WarehouseBloc>().add(RefreshWarehouses());
                },
              );
            },
          ),
          const WarehouseMap(),
        ],
      ),
    );
  }
  void _showWarehouseDetails(BuildContext context, Warehouse warehouse) {
    showDialog(
      context: context,
      builder: (context) => WarehouseDetailsDialog(warehouse: warehouse),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_tabController.index != 1) {
        _tabController.animateTo(1);
      }
      context.read<WarehouseBloc>().add(FocusOnWarehouse(warehouse: warehouse));
    });
  }
}