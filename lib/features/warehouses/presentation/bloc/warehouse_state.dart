// warehouse_state.dart
part of 'warehouse_bloc.dart';

enum WarehouseListStatus { initial, loading, success, failure }
enum WarehouseMapStatus { initial, loading, success, failure }
enum LocationStatus { initial, loading, success, failure }

class WarehouseState extends Equatable {
  final WarehouseListStatus listStatus;
  final WarehouseMapStatus mapStatus;
  final LocationStatus locationStatus;
  final List<Warehouse> warehouses;
  final List<WarehouseMapMarkerModel> mapMarkers;
  final LatLng? currentPosition;
  final bool shouldCenterMap;
  final String? errorMessage;
  final WarehouseFilter? currentFilter;
  final LatLngBounds? currentBounds;
  final double? currentZoom;
  final int currentPage;
  final bool hasReachedMax;
  final Warehouse? selectedWarehouse;
  final bool shouldCenterOnCurrentPosition;
  final bool shouldFocusOnWarehouse;
  final bool isRefreshing;
  final bool isDetailsOpen;

  const WarehouseState({
    this.listStatus = WarehouseListStatus.initial,
    this.mapStatus = WarehouseMapStatus.initial,
    this.locationStatus = LocationStatus.initial,
    this.warehouses = const [],
    this.mapMarkers = const [],
    this.currentPosition,
    this.shouldCenterMap = false,
    this.errorMessage,
    this.currentFilter,
    this.currentBounds,
    this.currentZoom,
    this.currentPage = 1,
    this.hasReachedMax = false,
    this.selectedWarehouse,
    this.isRefreshing = false,
    this.isDetailsOpen = false,
    this.shouldCenterOnCurrentPosition = false, this.shouldFocusOnWarehouse = false,
  });

  factory WarehouseState.initial() => const WarehouseState();

  WarehouseState copyWith({
    WarehouseListStatus? listStatus,
    WarehouseMapStatus? mapStatus,
    LocationStatus? locationStatus,
    List<Warehouse>? warehouses,
    List<WarehouseMapMarkerModel>? mapMarkers,
    LatLng? currentPosition,
    bool? shouldCenterMap,
    String? errorMessage,
    WarehouseFilter? currentFilter,
    LatLngBounds? currentBounds,
    double? currentZoom,
    int? currentPage,
    bool? hasReachedMax,
    Warehouse? selectedWarehouse,
    bool? isRefreshing,
    bool? isDetailsOpen,
    bool? shouldCenterOnCurrentPosition,
    bool? shouldFocusOnWarehouse,
  }) {
    return WarehouseState(
      listStatus: listStatus ?? this.listStatus,
      mapStatus: mapStatus ?? this.mapStatus,
      locationStatus: locationStatus ?? this.locationStatus,
      warehouses: warehouses ?? this.warehouses,
      mapMarkers: mapMarkers ?? this.mapMarkers,
      currentPosition: currentPosition ?? this.currentPosition,
      shouldCenterMap: shouldCenterMap ?? this.shouldCenterMap,
      errorMessage: errorMessage ?? this.errorMessage,
      currentFilter: currentFilter ?? this.currentFilter,
      currentBounds: currentBounds ?? this.currentBounds,
      currentZoom: currentZoom ?? this.currentZoom,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      selectedWarehouse: selectedWarehouse ?? this.selectedWarehouse,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isDetailsOpen: isDetailsOpen ?? this.isDetailsOpen,
      shouldCenterOnCurrentPosition: shouldCenterOnCurrentPosition ?? this.shouldCenterOnCurrentPosition,
        shouldFocusOnWarehouse: shouldFocusOnWarehouse ?? this.shouldFocusOnWarehouse
    );
  }

  @override
  List<Object?> get props => [
    listStatus,
    mapStatus,
    locationStatus,
    warehouses,
    mapMarkers,
    currentPosition,
    shouldCenterMap,
    errorMessage,
    currentFilter,
    currentBounds,
    currentZoom,
    currentPage,
    hasReachedMax,
    selectedWarehouse,
    isRefreshing,
    shouldCenterOnCurrentPosition,
    shouldFocusOnWarehouse
  ];
}