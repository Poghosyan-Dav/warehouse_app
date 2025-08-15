// warehouse_event.dart
part of 'warehouse_bloc.dart';

abstract class WarehouseEvent extends Equatable {
  const WarehouseEvent();

  @override
  List<Object?> get props => [];
}

class LoadWarehouses extends WarehouseEvent {
  final WarehouseFilter filter;
  final int page;

  const LoadWarehouses({required this.filter, required this.page});

  @override
  List<Object?> get props => [filter, page];
}

class LoadWarehouseMap extends WarehouseEvent {
  final WarehouseFilter filter;
  final LatLngBounds bounds;
  final double zoom;

  const LoadWarehouseMap({
    required this.filter,
    required this.bounds,
    required this.zoom,
  });

  @override
  List<Object?> get props => [filter, bounds, zoom];
}

class CenterToPosition extends WarehouseEvent {
  final LatLng position;
  const CenterToPosition(this.position);
}

class ShowWarehouseDetails extends WarehouseEvent {
  final Warehouse warehouse;

  const ShowWarehouseDetails({required this.warehouse});

  @override
  List<Object?> get props => [warehouse];
}

class ClearSelectedWarehouse extends WarehouseEvent {
  const ClearSelectedWarehouse();
}

class ApplyFilter extends WarehouseEvent {
  final WarehouseFilter filter;

  const ApplyFilter({required this.filter});

  @override
  List<Object?> get props => [filter];
}

class ResetFilter extends WarehouseEvent {}

class OpenAppSettings extends WarehouseEvent {}
class RefreshWarehouses extends WarehouseEvent {
  const RefreshWarehouses();

  @override
  List<Object> get props => [];
}
class MapZoomChanged extends WarehouseEvent {
  final double zoom;
  const MapZoomChanged({required this.zoom});
  @override
  List<Object?> get props => [zoom];
}

class FocusOnWarehouse extends WarehouseEvent {
  final Warehouse warehouse;

  const FocusOnWarehouse({required this.warehouse});

  @override
  List<Object?> get props => [warehouse];
}
class WarehouseMapCenterHandled extends WarehouseEvent {}
