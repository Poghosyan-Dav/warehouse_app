import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/warehouse_filter_model.dart';
import '../bloc/warehouse_bloc.dart';

class WarehouseFilterDialog extends StatefulWidget {
  final WarehouseFilter initialFilter;
  final Function(WarehouseFilter) onApplyFilter;
  final Function() onResetFilter;
  final WarehouseBloc warehouseBloc;
  const WarehouseFilterDialog({
    required this.initialFilter,
    required this.onApplyFilter,
    required this.onResetFilter,
    required this.warehouseBloc,
    super.key,
  });

  @override
  _WarehouseFilterDialogState createState() => _WarehouseFilterDialogState();
}

class _WarehouseFilterDialogState extends State<WarehouseFilterDialog> {
  late WarehouseFilter _currentFilter;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _currentFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Warehouses'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _currentFilter.searchQuery,
                decoration: const InputDecoration(labelText: 'Search'),
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  searchQuery: value,
                ),
              ),
              TextFormField(
                initialValue: _currentFilter.city,
                decoration: const InputDecoration(labelText: 'City'),
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  city: value,
                ),
              ),
              TextFormField(
                initialValue: _currentFilter.province,
                decoration: const InputDecoration(labelText: 'Province'),
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  province: value,
                ),
              ),
              TextFormField(
                initialValue: _currentFilter.postalCode?.toString(),
                decoration: const InputDecoration(labelText: 'Postal Code'),
                keyboardType: TextInputType.number,
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  postalCode: int.tryParse(value),
                ),
              ),
              _buildDropdown(
                label: 'Cross Docking',
                value: _currentFilter.crossDocking,
                items: FilterOption.values,
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  crossDocking: value,
                ),
              ),
              _buildDropdown(
                label: 'Local Delivery',
                value: _currentFilter.localDelivery,
                items: FilterOption.values,
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  localDelivery: value,
                ),
              ),
              _buildDropdown(
                label: 'Short Term Storage',
                value: _currentFilter.shortTermStorage,
                items: FilterOption.values,
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  shortTermStorage: value,
                ),
              ),
              _buildDropdown(
                label: 'Long Term Storage',
                value: _currentFilter.longTermStorage,
                items: FilterOption.values,
                onChanged: (value) => _currentFilter = _currentFilter.copyWith(
                  longTermStorage: value,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onResetFilter();
            Navigator.pop(context);
          },
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.warehouseBloc.add(ApplyFilter(filter: _currentFilter));
              Navigator.pop(context);
            }
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      decoration: InputDecoration(labelText: label),
      value: value,
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(item.toString().split('.').last),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}


