import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../domain/entites/warehouse_entity.dart';

class WarehouseListItem extends StatelessWidget {
  final Warehouse warehouse;
  final VoidCallback onTap;

  const WarehouseListItem({
    required this.warehouse,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          onTap();


        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          warehouse.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          warehouse.fullAddress,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (warehouse.imageUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: warehouse.imageUrl!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[200],
                            child: const Icon(Icons.warehouse, size: 40),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              _buildTypeIcons(),

              const SizedBox(height: 12),

              // Contact chips
              if (warehouse.phoneNumber != null || warehouse.email != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (warehouse.phoneNumber != null)
                      _buildContactChip(
                        icon: Icons.phone,
                        label: warehouse.phoneNumber!,
                        onTap: () => _launchPhone(warehouse.phoneNumber!),
                      ),
                    if (warehouse.email != null)
                      _buildContactChip(
                        icon: Icons.email,
                        label: warehouse.email!,
                        onTap: () => _launchEmail(warehouse.email!),
                      ),
                  ],
                ),

              const SizedBox(height: 12),

              _buildMapPreview(),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildMapPreview() {
    return SizedBox(
      height: 150,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: IgnorePointer(
          child: FlutterMap(
            options: MapOptions(
              interactiveFlags: InteractiveFlag.none,
              center: warehouse.location,
              zoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.warehouse_app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: warehouse.location,
                    width: 40,
                    height: 40,
                    builder: (ctx) => const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcons() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        if (warehouse.crossDocking)
          const _FeatureIcon(
            icon: Icons.swap_horiz,
            tooltip: 'Cross-docking available',
          ),
        if (warehouse.localDelivery)
          const _FeatureIcon(
            icon: Icons.local_shipping,
            tooltip: 'Local delivery available',
          ),
        if (warehouse.shortTermStorage)
          const _FeatureIcon(
            icon: Icons.calendar_today,
            tooltip: 'Short-term storage',
          ),
        if (warehouse.longTermStorage)
          const _FeatureIcon(
            icon: Icons.calendar_month,
            tooltip: 'Long-term storage',
          ),
      ],
    );
  }

  Widget _buildContactChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(
        label,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      onPressed: onTap,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      backgroundColor: Colors.grey[100],
      side: BorderSide.none,
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _FeatureIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;

  const _FeatureIcon({
    required this.icon,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}