import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart' hide LocationServiceDisabledException;
import 'package:latlong2/latlong.dart';
import '../exeptions/exeptions.dart'; // Fixed typo in "exceptions"

class LocationService {
  static const int _locationTimeoutSeconds = 15;
  final GeolocatorPlatform _geolocator;

  LocationService({GeolocatorPlatform? geolocator})
      : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  Future<LatLng> getCurrentLocation() async {
    try {
      if (!await _geolocator.isLocationServiceEnabled()) {
        throw const LocationServiceDisabledException();
      }

      final permission = await _checkAndRequestPermission();
      if (!_isPermissionGranted(permission)) {
        throw LocationPermissionDeniedException(permission);
      }

      final position = await _geolocator.getCurrentPosition(
        locationSettings: _createLocationSettings(),
      ).timeout(
        const Duration(seconds: _locationTimeoutSeconds),
        onTimeout: () => throw LocationServiceDisabledException(),
      );

      return LatLng(position.latitude, position.longitude);
    } on PlatformException catch (e) {
      _handlePlatformException(e);
      rethrow;
    }
  }

  Future<LocationPermission> _checkAndRequestPermission() async {
    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    return permission;
  }

  Future<void> openAppSettings() async {
    try {
      await _geolocator.openAppSettings();
    } on PlatformException catch (e) {
      _handlePlatformException(e);
    }
  }

  bool _isPermissionGranted(LocationPermission permission) {
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  LocationSettings _createLocationSettings() {
    return LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      timeLimit: const Duration(seconds: _locationTimeoutSeconds),
      distanceFilter: 0, //
    );
  }

  void _handlePlatformException(PlatformException e) {
    debugPrint('Location Service Error: ${e.code} - ${e.message}');
  }
}