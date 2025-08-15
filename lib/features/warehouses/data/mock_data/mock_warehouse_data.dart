import 'package:latlong2/latlong.dart';
import '../../domain/entites/warehouse_entity.dart';
import '../../data/models/warehouse_model.dart';

class MockWarehouseData {
  static WarehouseModel createMockWarehouse({
    required LatLng location,
    int? mockId,
    String? customName,
    int? clusterCount,
  }) {
    return WarehouseModel(
      id: mockId ?? 999,
      name: customName ?? 'Sample Warehouse ${mockId ?? ''}',
      address: clusterCount != null
          ? 'Area with $clusterCount warehouses'
          : '123 Storage Street',
      city: 'Warehouse City',
      postalCode: 'WC12345',
      phoneNumber: '+1 (555) 123-4567',
      email: 'info@mockwarehouse.com',
      description: clusterCount != null
          ? 'This represents $clusterCount warehouses in the area.'
          : 'Sample warehouse for demonstration purposes.',
      location: location,
      workingHours: {
        'Monday': '8:00 AM - 6:00 PM',
        'Tuesday': '8:00 AM - 6:00 PM',
        'Wednesday': '8:00 AM - 6:00 PM',
        'Thursday': '8:00 AM - 6:00 PM',
        'Friday': '8:00 AM - 6:00 PM',
        'Saturday': '9:00 AM - 3:00 PM',
        'Sunday': 'Closed',
      },
      crossDocking: true,
      localDelivery: true,
      services: ['Storage', 'Packing', 'Shipping', 'Logistics'],
      shortTermStorage: true,
      longTermStorage: true,
      imageUrl: 'https://jt-prod-uploads.s3.us-west-2.amazonaws.com/trip/warehouse-1755200886411-86134920.webp',
      link: 'https://mockwarehouse.com',
      province: Province(
        id: 1,
        name: 'Mock Province',
        iso: 'mp',
      ),
    );
  }

  static List<WarehouseModel> createMockWarehouseList({int count = 3}) {
    return List.generate(count, (index) {
      return createMockWarehouse(
          location: LatLng(
            40.7128 + (index * 0.01),
            -74.0060 + (index * 0.01),
          ));
      });
  }
}