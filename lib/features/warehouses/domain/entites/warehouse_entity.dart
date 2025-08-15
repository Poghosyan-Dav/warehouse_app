import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class Warehouse extends Equatable {
  final int id;
  final String name;
  final String address;
  final String city;
  final String postalCode;
  final String? phoneNumber;
  final String? email;
  final String? description;
  final LatLng location;
  final Map<String, String?> workingHours;
  final bool crossDocking;
  final bool localDelivery;
  final List<String> services;
  final bool shortTermStorage;
  final bool longTermStorage;
  final String? imageUrl;
  final String? link;
  final Province province;

  const Warehouse({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.postalCode,
    this.phoneNumber,
    this.email,
    this.description,
    required this.location,
    required this.workingHours,
    required this.crossDocking,
    required this.localDelivery,
    required this.services,
    required this.shortTermStorage,
    required this.longTermStorage,
    this.imageUrl,
    this.link,
    required this.province,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    try {
      return Warehouse(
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
      throw FormatException('Failed to parse Warehouse: $e\n$stackTrace');
    }
  }

  String get fullAddress => '$address, $city, ${province.iso} $postalCode';

  Warehouse copyWith({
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
    return Warehouse(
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

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    city,
    postalCode,
    phoneNumber,
    email,
    description,
    location,
    workingHours,
    crossDocking,
    localDelivery,
    services,
    shortTermStorage,
    longTermStorage,
    imageUrl,
    link,
    province,
  ];
}

class Province extends Equatable {
  final int id;
  final String iso;
  final String name;

  const Province({
    required this.id,
    required this.iso,
    required this.name,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['id'] as int,
      iso: json['iso'] as String,
      name: json['name'] as String,
    );
  }

  Province copyWith({
    int? id,
    String? iso,
    String? name,
  }) {
    return Province(
      id: id ?? this.id,
      iso: iso ?? this.iso,
      name: name ?? this.name,
    );
  }

  @override
  List<Object> get props => [id, iso, name];
}

