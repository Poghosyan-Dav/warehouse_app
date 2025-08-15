import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' hide LocationServiceDisabledException;
import 'package:latlong2/latlong.dart';

import '../../../../core/exeptions/exeptions.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/services/location_service.dart';
import '../../data/models/warehouse_filter_model.dart';
import '../../data/models/warehouse_map_marker.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../../domain/usecase/get_warehouse_map.dart';
import '../../domain/usecase/get_warehouses.dart';

part 'warehouse_event.dart';
part 'warehouse_state.dart';

class WarehouseBloc extends Bloc<WarehouseEvent, WarehouseState> {
  final GetWarehouses getWarehouses;
  final GetWarehouseMap getWarehouseMap;
  final LocationService locationService;
  LatLngBounds? _currentBounds;
  double? _currentZoom;
  Timer? _mapDebounceTimer;
  static const mapDebounceDuration = Duration(milliseconds: 500);
  Timer? _debounceTimer;
  StreamSubscription? _locationSubscription;
  final NetworkInfo networkInfo;
  StreamSubscription? _connectivitySubscription;

  static  LatLngBounds worldBounds = LatLngBounds(
    LatLng(-85, -180),
    LatLng(85, 180),
  );
  WarehouseBloc({
    required this.networkInfo,
    required this.getWarehouses,
    required this.getWarehouseMap,
    required this.locationService,
  }) : super(WarehouseState.initial()) {
    on<LoadWarehouses>(_onLoadWarehouses);
    on<LoadWarehouseMap>(_onLoadWarehouseMap);
    on<CenterToPosition>(_onCenterToCurrentLocation);
    on<ShowWarehouseDetails>(_onShowWarehouseDetails);
    on<ClearSelectedWarehouse>(_onClearSelectedWarehouse);
    on<ApplyFilter>(_onApplyFilter);
    on<ResetFilter>(_onResetFilter);
    on<OpenAppSettings>(_onOpenAppSettings);
    on<RefreshWarehouses>(_onRefreshWarehouses);
    on<MapZoomChanged>(_onMapZoomChanged);
    on<FocusOnWarehouse>(_onFocusOnWarehouse);
    on<WarehouseMapCenterHandled>(_onWarehouseMapCenterHandled);

    _setupConnectivityListener();

  }
  void _setupConnectivityListener() {
    _connectivitySubscription = networkInfo.onConnectionChanged.listen((isConnected) {
      if (isConnected && state.warehouses.isEmpty) {
        add(LoadWarehouses(
          filter: state.currentFilter ?? WarehouseFilter.initial(),
          page: 1,
        ));
      }
    });
  }
  Future<void> _onLoadWarehouses(
      LoadWarehouses event,
      Emitter<WarehouseState> emit,
      ) async {
    try {
      if (!await networkInfo.isConnected) {
        emit(state.copyWith(
          listStatus: WarehouseListStatus.failure,
          errorMessage: 'No internet connection',
        ));
        return;
      }
      if (event.page < 1) {
        emit(state.copyWith(
          listStatus: WarehouseListStatus.failure,
          errorMessage: 'Invalid page number',
        ));
        return;
      }
      final isFirstPage = event.page == 1;

      emit(state.copyWith(
        listStatus: WarehouseListStatus.loading,
        warehouses: isFirstPage ? [] : state.warehouses,
        errorMessage: null,
      ));

      final result = await getWarehouses(WarehousesParams(
        filter: event.filter,
        page: event.page,
      ));

      result.fold(
            (failure) => emit(state.copyWith(
          listStatus: WarehouseListStatus.failure,
          errorMessage: failure.message,

        )),
            (newWarehouses) => emit(state.copyWith(
          listStatus: WarehouseListStatus.success,
          warehouses: [...state.warehouses, ...newWarehouses],
          hasReachedMax: newWarehouses.isEmpty,
          currentPage: event.page,

        )),

      );
    } on SocketException {
      emit(state.copyWith(
        listStatus: WarehouseListStatus.failure,
        errorMessage: 'Network error. Please check your connection.',
      ));
    }catch (e, stackTrace) {
      debugPrint('Load warehouses error: $e\n$stackTrace');
      emit(state.copyWith(
        listStatus: WarehouseListStatus.failure,
        errorMessage: 'Failed to load warehouses: ${_getReadableError(e)}',
      ));
    }
  }
  Future<void> _onLoadWarehouseMap(
      LoadWarehouseMap event,
      Emitter<WarehouseState> emit,
      ) async {

    if (event.bounds.southWest.latitude == event.bounds.northEast.latitude ||
        event.bounds.southWest.longitude == event.bounds.northEast.longitude) {
      emit(state.copyWith(
        mapStatus: WarehouseMapStatus.failure,
        errorMessage: 'Invalid map bounds',
      ));
      return;
    }
    _debounceTimer?.cancel();

    final completer = Completer<void>();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        emit(state.copyWith(mapStatus: WarehouseMapStatus.loading));

        final validatedBounds = _validateBounds(event.bounds);

        final result = await getWarehouseMap(MapParams(
          filter: event.filter,
          bounds: validatedBounds,
          zoom: event.zoom,
        ));

        if (isClosed) {
          completer.complete();
          return;
        }

        result.fold(
              (failure) => emit(state.copyWith(
            mapStatus: WarehouseMapStatus.failure,
            errorMessage: failure.message,
          )),
              (markers) => emit(state.copyWith(
            mapStatus: WarehouseMapStatus.success,
            mapMarkers: markers,
            currentBounds: validatedBounds,
            currentZoom: event.zoom,
          )),
        );
      } catch (e) {
        debugPrint("_onLoadWarehouseMap stexic $e");

        if (!isClosed) {
          emit(state.copyWith(
            mapStatus: WarehouseMapStatus.failure,
            errorMessage: 'Failed to load map data: ${e.toString()}',
          ));
        }
      } finally {
        completer.complete();
      }
    });

    await completer.future;
  }

  LatLngBounds _validateBounds(LatLngBounds bounds) {
    final southWest = LatLng(
      bounds.southWest.latitude.clamp(-85.0, 85.0),
      bounds.southWest.longitude.clamp(-180.0, 180.0),
    );
    final northEast = LatLng(
      bounds.northEast.latitude.clamp(-85.0, 85.0),
      bounds.northEast.longitude.clamp(-180.0, 180.0),
    );
    return LatLngBounds(southWest, northEast);
  }

  Future<void> _onCenterToCurrentLocation(
      CenterToPosition event,
      Emitter<WarehouseState> emit,
      ) async {
    emit(state.copyWith(
      locationStatus: LocationStatus.loading,
      errorMessage: null,
      shouldCenterMap: false,
    ));

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw LocationServiceDisabledException();
      }

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final newPermission = await Geolocator.requestPermission();
        if (newPermission != LocationPermission.whileInUse &&
            newPermission != LocationPermission.always) {
          throw LocationPermissionDeniedException(newPermission);
        }
      } else if (permission == LocationPermission.deniedForever) {
        throw LocationPermissionDeniedException(permission);
      }

      emit(state.copyWith(
        currentPosition: event.position,
        shouldCenterMap: true,
      ));

      if (state.currentBounds != null) {
        add(LoadWarehouseMap(
          filter: state.currentFilter ?? WarehouseFilter.initial(),
          bounds: state.currentBounds!,
          zoom: 14, // Good zoom level for showing user location
        ));
      }

    } on LocationServiceDisabledException {
      emit(state.copyWith(
        locationStatus: LocationStatus.failure,
        errorMessage: 'Location services are disabled. Please enable them.',
      ));
    } on LocationPermissionDeniedException catch (e) {
      emit(state.copyWith(
        locationStatus: LocationStatus.failure,
        errorMessage: e.isPermanent
            ? 'Location permissions permanently denied. Please enable in app settings.'
            : 'Location permissions are required.',
      ));
    } on TimeoutException {
      emit(state.copyWith(
        locationStatus: LocationStatus.failure,
        errorMessage: 'Location request timed out. Please try again.',
      ));
    } catch (e) {
      emit(state.copyWith(
        locationStatus: LocationStatus.failure,
        errorMessage: 'Failed to get location: ${e.toString()}',
      ));
    }
  }
  void _onShowWarehouseDetails(
      ShowWarehouseDetails event,
      Emitter<WarehouseState> emit,
      ) {
    if (state.selectedWarehouse != event.warehouse || !state.isDetailsOpen) {
      emit(state.copyWith(
        selectedWarehouse: event.warehouse,
        isDetailsOpen: true,
        shouldCenterMap: true,
      ));
    }
  }

  void _onClearSelectedWarehouse(
      ClearSelectedWarehouse event,
      Emitter<WarehouseState> emit,
      ) {
    emit(state.copyWith(
      selectedWarehouse: null,
      isDetailsOpen: false,
      shouldCenterMap: false,
    ));
  }
  void _onApplyFilter(
      ApplyFilter event,
      Emitter<WarehouseState> emit,
      ) {
    emit(state.copyWith(
      currentFilter: event.filter,
      warehouses: [],
      hasReachedMax: false,
      currentPage: 1,
    ));
    add(LoadWarehouses(filter: event.filter, page: 1));

    if (state.currentBounds != null) {
      add(LoadWarehouseMap(
        filter: event.filter,
        bounds: state.currentBounds!,
        zoom: state.currentZoom ?? 12,
      ));
    }
  }

  void _onResetFilter(
      ResetFilter event,
      Emitter<WarehouseState> emit,
      ) {
    final initialFilter = WarehouseFilter.initial();
    emit(state.copyWith(
      currentFilter: initialFilter,
      warehouses: [],
      hasReachedMax: false,
      currentPage: 1,
    ));
    add(LoadWarehouses(filter: initialFilter, page: 1));

    if (state.currentBounds != null) {
      add(LoadWarehouseMap(
        filter: initialFilter,
        bounds: state.currentBounds!,
        zoom: state.currentZoom ?? 12,
      ));
    }
  }

  Future<void> _onOpenAppSettings(
      OpenAppSettings event,
      Emitter<WarehouseState> emit,
      ) async {
    try {
      await locationService.openAppSettings();
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to open app settings: ${e.toString()}',
      ));
    }
  }

  String _getReadableError(dynamic error) {
    if (error is TypeError) {
      return 'Data format error. Please try again later.';
    }
    return error.toString();
  }
  Future<void> _onRefreshWarehouses(
      RefreshWarehouses event,
      Emitter<WarehouseState> emit,
      ) async {
    if (!await networkInfo.isConnected) {
      emit(state.copyWith(
        errorMessage: 'No internet connection',
      ));
      return;
    }

    emit(state.copyWith(isRefreshing: true));

    try {
      final result = await getWarehouses(WarehousesParams(
        filter: state.currentFilter ?? WarehouseFilter.initial(),
        page: 1,
      ));

      result.fold(
            (failure) => emit(state.copyWith(
          isRefreshing: false,
          errorMessage: failure.message,
        )),
            (warehouses) => emit(state.copyWith(
          isRefreshing: false,
          warehouses: warehouses,
          hasReachedMax: warehouses.isEmpty,
          currentPage: 1,
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        isRefreshing: false,
        errorMessage: 'Refresh failed: ${e.toString()}',
      ));
    }
  }
  void _onMapZoomChanged(
      MapZoomChanged event,
      Emitter<WarehouseState> emit,
      ) {
    emit(state.copyWith(currentZoom: event.zoom));
  }

  Future<void> _onFocusOnWarehouse(
      FocusOnWarehouse event,
      Emitter<WarehouseState> emit,
      ) async {

    if (!state.warehouses.contains(event.warehouse)) {
      emit(state.copyWith(
        errorMessage: 'Warehouse not found in current list',
      ));
      return;
    }
    emit(state.copyWith(
      selectedWarehouse: event.warehouse,
      isDetailsOpen: true,
      shouldCenterMap: true,
      shouldCenterOnCurrentPosition: false,
      shouldFocusOnWarehouse: true,
    ));
  }

  void _onWarehouseMapCenterHandled(
      WarehouseMapCenterHandled event,
      Emitter<WarehouseState> emit,
      ) {
    emit(state.copyWith(
      shouldCenterMap: false,
      shouldCenterOnCurrentPosition: false,
      shouldFocusOnWarehouse: false,
    ));
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _connectivitySubscription?.cancel();
    _mapDebounceTimer?.cancel();
    return super.close();
  }
}