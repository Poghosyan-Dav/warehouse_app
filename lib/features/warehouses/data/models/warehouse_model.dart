import 'package:latlong2/latlong.dart';

import '../../domain/entites/warehouse_entity.dart';

class WarehouseModel extends Warehouse {
  const WarehouseModel({
    required int id,
    required String name,
    required String address,
    required String city,
    required String postalCode,
    String? phoneNumber,
    String? email,
    String? description,
    required LatLng location,
    required Map<String, String?> workingHours,
    required bool crossDocking,
    required bool localDelivery,
    required List<String> services,
    required bool shortTermStorage,
    required bool longTermStorage,
    String? imageUrl,
    String? link,
    required Province province,
  }) : super(
    id: id,
    name: name,
    address: address,
    city: city,
    postalCode: postalCode,
    phoneNumber: phoneNumber,
    email: email,
    description: description,
    location: location,
    workingHours: workingHours,
    crossDocking: crossDocking,
    localDelivery: localDelivery,
    services: services,
    shortTermStorage: shortTermStorage,
    longTermStorage: longTermStorage,
    imageUrl: imageUrl,
    link: link,
    province: province,
  );

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    try {
      return WarehouseModel(
        id: json['id'] as int,
        name: json['name'] as String,
        address: json['address'] as String,
        city: json['city'] as String,
        postalCode: json['postalCode'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        email: json['email'] as String?,
        description: json['description'] as String?,
        location: LatLng(
          double.parse(json['latitude'] as String),
          double.parse(json['longitude'] as String),
        ),
        workingHours: (json['workingHours'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(key, value?.toString()),
        ),
        crossDocking: json['crossDocking'] as bool? ?? false,
        localDelivery: json['localDelivery'] as bool? ?? false,
        services: List<String>.from(json['services'] as List? ?? []),
        shortTermStorage: json['shortTermStorage'] as bool? ?? false,
        longTermStorage: json['longTermStorage'] as bool? ?? false,
        imageUrl: json['imageUrl'] as String?,
        link: json['link'] as String?,
        province: Province.fromJson(json['Province'] as Map<String, dynamic>),
      );
    } catch (e, stackTrace) {
      throw FormatException('Failed to parse WarehouseModel: $e\n$stackTrace');
    }
  }

  @override
  WarehouseModel copyWith({
    int? id,
    String? name,
    String? address,
    String? city,
    String? postalCode,
    String? phoneNumber,
    String? email,
    String? description,
    LatLng? location,
    Map<String, String?>? workingHours,
    bool? crossDocking,
    bool? localDelivery,
    List<String>? services,
    bool? shortTermStorage,
    bool? longTermStorage,
    String? imageUrl,
    String? link,
    Province? province,
  }) {
    return WarehouseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      description: description ?? this.description,
      location: location ?? this.location,
      workingHours: workingHours ?? this.workingHours,
      crossDocking: crossDocking ?? this.crossDocking,
      localDelivery: localDelivery ?? this.localDelivery,
      services: services ?? this.services,
      shortTermStorage: shortTermStorage ?? this.shortTermStorage,
      longTermStorage: longTermStorage ?? this.longTermStorage,
      imageUrl: imageUrl ?? this.imageUrl,
      link: link ?? this.link,
      province: province ?? this.province,
    );
  }

  Warehouse toEntity() {
    return Warehouse(
      id: id,
      name: name,
      address: address,
      city: city,
      postalCode: postalCode,
      phoneNumber: phoneNumber,
      email: email,
      description: description,
      location: location,
      workingHours: workingHours,
      crossDocking: crossDocking,
      localDelivery: localDelivery,
      services: services,
      shortTermStorage: shortTermStorage,
      longTermStorage: longTermStorage,
      imageUrl: imageUrl,
      link: link,
      province: province,
    );
  }

  factory WarehouseModel.fromEntity(Warehouse warehouse) {
    return WarehouseModel(
      id: warehouse.id,
      name: warehouse.name,
      address: warehouse.address,
      city: warehouse.city,
      postalCode: warehouse.postalCode,
      phoneNumber: warehouse.phoneNumber,
      email: warehouse.email,
      description: warehouse.description,
      location: warehouse.location,
      workingHours: warehouse.workingHours,
      crossDocking: warehouse.crossDocking,
      localDelivery: warehouse.localDelivery,
      services: warehouse.services,
      shortTermStorage: warehouse.shortTermStorage,
      longTermStorage: warehouse.longTermStorage,
      imageUrl: warehouse.imageUrl,
      link: warehouse.link,
      province: warehouse.province,
    );
  }
}
