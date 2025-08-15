import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../domain/entites/warehouse_entity.dart';
import '../bloc/warehouse_bloc.dart';

class WarehouseDetailsDialog extends StatelessWidget {
  final Warehouse warehouse;
  final PageController? pageController;

  const WarehouseDetailsDialog({
    required this.warehouse,
    this.pageController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      warehouse.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              if (warehouse.imageUrl != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: warehouse.imageUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 180,
                      placeholder: (context, url) => Container(
                        height: 180,
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 180,
                        color: Colors.grey[200],
                        child: const Icon(Icons.warehouse, size: 48),
                      ),
                    ),
                  ),
                ),
              // Modified address row
              _buildAddressRow(context, warehouse),
              if (warehouse.email != null)
                _buildClickableDetailRow(
                  context,
                  Icons.email,
                  warehouse.email!,
                      () => _launchEmail(warehouse.email!),
                ),
              if (warehouse.phoneNumber != null)
                _buildClickableDetailRow(
                  context,
                  Icons.phone,
                  warehouse.phoneNumber!,
                      () => _launchPhoneCall(warehouse.phoneNumber!,),
                ),
              if (warehouse.description != null)
                _buildDetailRow(Icons.info, warehouse.description!),

              const SizedBox(height: 16),
              const Text('Working Hours:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              ...warehouse.workingHours.entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text('${entry.key}:',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                    ),
                    Text(entry.value ?? "Closed"),
                  ],
                ),
              )),

              const SizedBox(height: 16),
              const Text('Services:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: warehouse.services
                    .map((service) => Chip(
                  label: Text(service),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ))
                    .toList(),
              ),

              const SizedBox(height: 16),
              const Text('Storage Options:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              if (warehouse.shortTermStorage)
                _buildFeatureItem(Icons.check, 'Short-term storage available'),
              if (warehouse.longTermStorage)
                _buildFeatureItem(Icons.check, 'Long-term storage available'),
              if (warehouse.crossDocking)
                _buildFeatureItem(Icons.check, 'Cross-docking available'),
              if (warehouse.localDelivery)
                _buildFeatureItem(Icons.check, 'Local delivery available'),

              const SizedBox(height: 16),
              if (warehouse.link != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Visit Website'),
                    onPressed: () => _launchUrl(warehouse.link!),
                  ),
                ),

              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (warehouse.address.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.content_copy),
                      tooltip: 'Copy Address',
                      onPressed: () => _copyToClipboard(
                          context, warehouse.fullAddress, 'Address copied'),
                    ),
                  if (warehouse.email != null)
                    IconButton(
                      icon: const Icon(Icons.email),
                      tooltip: 'Send Email',
                      onPressed: () => _launchEmail(warehouse.email!),
                    ),
                  if (warehouse.phoneNumber != null)
                    IconButton(
                      icon: const Icon(Icons.phone),
                      tooltip: 'Call',
                      onPressed: () => _launchPhoneCall(warehouse.phoneNumber!,),
                    ),
                  if (warehouse.location != null)
                    IconButton(
                      icon: const Icon(Icons.map),
                      tooltip: 'Open in Maps',
                      onPressed: () => _openInMaps(warehouse.location!),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressRow(BuildContext context, Warehouse warehouse) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.pop(context); // Close the dialog first
          _showLocationOnMap(context, warehouse.location);
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_on, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                warehouse.fullAddress,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 16),
          ],
        ),
      ),
    );
  }

  void _showLocationOnMap(BuildContext context, LatLng? location) {
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location not available')),
      );
      return;
    }

    if (pageController != null) {
      pageController!.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ).then((_) {
        _centerMapOnLocation(context, warehouse);
      });
    } else {
      _centerMapOnLocation(context, warehouse);
    }
  }

  void _centerMapOnLocation(BuildContext context, Warehouse warehouse) {
    final warehouseBloc = context.read<WarehouseBloc>();
    warehouseBloc.add(ShowWarehouseDetails(warehouse: warehouse));
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildClickableDetailRow(
      BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
  Future<void> _launchPhoneCall(String rawPhone) async {
    try {
      final phone = rawPhone.split('/').first.trim();

      final uri = Platform.isIOS
          ? Uri.parse('telprompt:$phone')
          : Uri.parse('tel:$phone');

      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: Platform.isIOS
              ? LaunchMode.externalApplication
              : LaunchMode.platformDefault,
        );
      } else {
        throw 'Phone calls not supported';
      }
    } on PlatformException catch (e) {
      debugPrint('Call failed: ${e.message}');
      _showCallError(e.message ?? 'Unknown error');
    } catch (e) {
      debugPrint('Unexpected error: $e');
      _showCallError(e.toString());
    }
  }

  void _showCallError(String message) {
  }
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openInMaps(LatLng location) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${location.latitude},${location.longitude}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}