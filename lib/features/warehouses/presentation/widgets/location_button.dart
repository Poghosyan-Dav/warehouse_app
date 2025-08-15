import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationButton extends StatefulWidget {
  const LocationButton({super.key, required this.onLocationFound});

  final Function(LatLng) onLocationFound;

  @override
  State<LocationButton> createState() => _LocationButtonState();
}

class _LocationButtonState extends State<LocationButton> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handlePress() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled. Please enable them.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          throw 'Location permissions are required';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied. Please enable them in app settings.';
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      widget.onLocationFound(LatLng(position.latitude, position.longitude));

    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      _showSnackBar();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar() {
    if (_errorMessage == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_errorMessage!),
        action: _errorMessage!.contains('permission')
            ? SnackBarAction(
          label: 'SETTINGS',
          onPressed: () => Geolocator.openAppSettings(),
        )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Widget _getIcon() {
    if (_isLoading) {
      return const CircularProgressIndicator(color: Colors.white);
    }
    if (_errorMessage != null) {
      return const Icon(Icons.location_disabled);
    }
    return const Icon(Icons.my_location);
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: true,
      tooltip: 'Center to my location',
      onPressed: _handlePress,
      child: _getIcon(),
    );
  }
}