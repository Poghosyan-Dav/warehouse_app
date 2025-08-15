import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warehouse_app/features/warehouses/data/models/warehouse_filter_model.dart';
import 'package:warehouse_app/features/warehouses/presentation/bloc/warehouse_bloc.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/warehouse_filter.dart';

class WarehouseFilterButton extends StatelessWidget {
  const WarehouseFilterButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        return IconButton(
          icon: Stack(
            children: [
              const Icon(Icons.filter_alt),
              if (_hasActiveFilters(state.currentFilter))
                Positioned(
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                  ),
                ),
            ],
          ),
          onPressed: () => _showFilterDialog(context, state),
        );
      },
    );
  }

  bool _hasActiveFilters(WarehouseFilter? filter) {
    if (filter == null) return false;
    return filter.searchQuery?.isNotEmpty == true ||
        filter.city?.isNotEmpty == true ||
        filter.province?.isNotEmpty == true ||
        filter.postalCode != null ||
        filter.crossDocking != FilterOption.both ||
        filter.localDelivery != FilterOption.both ||
        filter.shortTermStorage != FilterOption.both ||
        filter.longTermStorage != FilterOption.both;
  }

  void _showFilterDialog(BuildContext context, WarehouseState state) {
    showDialog(
      context: context,
      builder: (context) => WarehouseFilterDialog(
        initialFilter: state.currentFilter ?? WarehouseFilter.initial(),
        onApplyFilter: (filter) {
          context.read<WarehouseBloc>().add(ApplyFilter(filter: filter));
        },
        onResetFilter: () {
          context.read<WarehouseBloc>().add(ResetFilter());
        },
        warehouseBloc: context.read<WarehouseBloc>(),
      ),
    );
  }
}