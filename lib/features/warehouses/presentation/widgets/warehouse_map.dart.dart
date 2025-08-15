import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/warehouse_details.dart';

import '../../data/mock_data/mock_warehouse_data.dart';
import '../../data/models/warehouse_filter_model.dart';
import '../../data/models/warehouse_map_marker.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../bloc/warehouse_bloc.dart';
const _kZoomAnimationDuration = Duration(milliseconds: 500);
const _kDebounceDuration = Duration(milliseconds: 300);
class WarehouseMap extends StatefulWidget {
  final bool isFullScreen;

  const WarehouseMap({this.isFullScreen = false,
    super.key});

  @override
  State<WarehouseMap> createState() => _WarehouseMapState();
}

class _WarehouseMapState extends State<WarehouseMap> {
  final MapController _mapController = MapController();
  LatLngBounds? _lastBounds;
  double _lastZoom = 5.0;
  bool _isLoadingCluster = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // context.read<WarehouseBloc>().stream.listen((state) {
    //   if (  state.shouldCenterMap && state.selectedWarehouse != null && mounted) {
    //     _focusOnWarehouse(state.selectedWarehouse!);
    //
    //   }
    //
    // });
  }


  void _focusOnWarehouse(Warehouse warehouse) {
    _mapController.move(warehouse.location, 15.0);

  }
  void _loadInitialData() {
    final bounds = LatLngBounds(
      LatLng(24.396308, -125.0),
      LatLng(49.384358, -66.93457),
    );
    _lastBounds = bounds;
    context.read<WarehouseBloc>().add(LoadWarehouseMap(
      filter: WarehouseFilter.initial(),
      bounds: bounds,
      zoom: _lastZoom,
    ));
  }
  void _showClusterPreview(WarehouseMapMarkerModel cluster) {
    if (cluster.count == null || cluster.count! <= 0) return;


    // For clusters with multiple warehouses, show the existing bottom sheet
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${cluster.count} warehouses in this area',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to zoom in and view details',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _handleClusterTap(cluster);
                },
                child: const Text('View Area'),
              ),
            ],
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                bounds: _lastBounds ?? WarehouseBloc.worldBounds,
                boundsOptions: const FitBoundsOptions(padding: EdgeInsets.all(16)),
                zoom: _lastZoom,
                onMapReady: () {
                  if (state.shouldCenterMap && mounted) {
                    if (state.shouldCenterOnCurrentPosition && state.currentPosition != null) {
                      _mapController.move(state.currentPosition!, _lastZoom);
                    } else if (state.shouldFocusOnWarehouse && state.selectedWarehouse != null) {
                      _focusOnWarehouse(state.selectedWarehouse!);
                    }

                    context.read<WarehouseBloc>().add(WarehouseMapCenterHandled());
                  }

                },
                onPositionChanged: (position, hasGesture) {
                  if (hasGesture) {
                    _lastBounds = position.bounds;
                    _lastZoom = position.zoom!;
                    _debounceLoadMapData();
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.warehouse_app',
                ),
                MarkerLayer(
                  markers: _buildClusterMarkers(state),
                ),
              ],
            ),
            if (!widget.isFullScreen)
              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton(
                  mini: true,
                  tooltip: 'Open fullscreen map',
                  onPressed: () {
                    Navigator.pushNamed(context, '/map');
                  },
                  child: const Icon(Icons.fullscreen),
                ),
              ),
            Positioned(
              bottom: widget.isFullScreen ? 16 : 80,
              right: 16,
              child: FloatingActionButton(
                mini: true,
                tooltip: 'Refresh map data',
                onPressed: _loadInitialData,
                child: const Icon(Icons.refresh),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Marker> _buildClusterMarkers(WarehouseState state) {
    return state.mapMarkers.map((marker) {
      final count = marker.count ?? 0;
      final size = _calculateClusterSize(count);
      final isSelectedCluster = _isLoadingCluster &&
          marker.location == state.selectedWarehouse?.location;

      return Marker(
        point: marker.location,
        width: size,
        height: size,
        builder: (ctx) =>
            GestureDetector(
              onTap: () {
                if (marker.isCluster) {
                  _showClusterPreview(marker);
                } else {
                  context.read<WarehouseBloc>().add(
                    ShowWarehouseDetails(warehouse: marker.warehouse!),
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelectedCluster
                      ? Colors.blue
                      : _getClusterColor(count),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: isSelectedCluster ? 3 : 2,
                  ),
                ),
                child: Center(
                  child: _isLoadingCluster && isSelectedCluster
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  )
                      : Text(
                    count.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: _calculateFontSize(count),
                    ),
                  ),
                ),
              ),
            ),
      );
    }).toList();
  }
  double _calculateClusterSize(int count) {
    if (count < 10) return 40;
    if (count < 50) return 50;
    if (count < 100) return 60;
    return 70;
  }

  double _calculateFontSize(int count) {
    if (count < 10) return 14;
    if (count < 50) return 16;
    if (count < 100) return 18;
    return 20;
  }

  Color _getClusterColor(int count) {
    if (count < 10) return Colors.pinkAccent;
    if (count < 50) return Colors.green;
    if (count < 100) return Colors.orange;
    return Colors.red;
  }
  void _handleClusterTap(WarehouseMapMarkerModel cluster) {
    if (_isLoadingCluster) return;

    final mockWarehouse = MockWarehouseData.createMockWarehouse(
      location: cluster.location,
      clusterCount: cluster.count,
    );

    showDialog(
      context: context,
      builder: (context) => WarehouseDetailsDialog(
        warehouse: mockWarehouse.toEntity(),
      ),
    );
      setState(() => _isLoadingCluster = true);

      final bounds = cluster.bounds ?? LatLngBounds(
        LatLng(cluster.location.latitude - 0.1, cluster.location.longitude - 0.1),
        LatLng(cluster.location.latitude + 0.1, cluster.location.longitude + 0.1),
      );

      _mapController.fitBounds(
        bounds,
        options: FitBoundsOptions(
          padding: const EdgeInsets.all(48),
        ),
      );

      Future.delayed(_kZoomAnimationDuration, () {
        if (!mounted) return;
        setState(() {
          _lastZoom = _mapController.zoom;
          _lastBounds = _mapController.bounds;
        });
        _debounceLoadMapData();
        setState(() => _isLoadingCluster = false);
      });
  }
  // void _handleClusterTap(WarehouseMapMarkerModel cluster) {
  //   if (_isLoadingCluster) return;
  //
  //
  //   if (!cluster.isCluster && cluster.warehouse != null) {
  //     showDialog(
  //       context: context,
  //       builder: (context) => WarehouseDetailsDialog(
  //         warehouse: cluster.warehouse!,
  //       ),
  //     );
  //     return;
  //   }
  //
  //   setState(() => _isLoadingCluster = true);
  //
  //   final bounds = cluster.bounds ?? LatLngBounds(
  //     LatLng(cluster.location.latitude - 0.1, cluster.location.longitude - 0.1),
  //     LatLng(cluster.location.latitude + 0.1, cluster.location.longitude + 0.1),
  //   );
  //
  //   _mapController.fitBounds(
  //     bounds,
  //     options: FitBoundsOptions(
  //       padding: const EdgeInsets.all(48),
  //     ),
  //   );
  //
  //   Future.delayed(_kZoomAnimationDuration, () {
  //     if (!mounted) return;
  //     setState(() {
  //       _lastZoom = _mapController.zoom;
  //       _lastBounds = _mapController.bounds;
  //     });
  //     _debounceLoadMapData();
  //     setState(() => _isLoadingCluster = false);
  //   });
  // }

  Timer? _debounceTimer;
  void _debounceLoadMapData() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_kDebounceDuration, () {
      if (!mounted) return;
      final bloc = context.read<WarehouseBloc>();
      bloc.add(LoadWarehouseMap(
        filter: bloc.state.currentFilter ?? WarehouseFilter.initial(),
        bounds: _lastBounds!,
        zoom: _lastZoom,
      ));
    });
}
  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}