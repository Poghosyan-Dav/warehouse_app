import 'package:equatable/equatable.dart';

enum FilterOption { both, yes, no }

class WarehouseFilter extends Equatable {
  final String? searchQuery;
  final String? city;
  final String? province;
  final int? postalCode;
  final FilterOption crossDocking;
  final FilterOption localDelivery;
  final FilterOption shortTermStorage;
  final FilterOption longTermStorage;

  const WarehouseFilter({
    this.searchQuery,
    this.city,
    this.province,
    this.postalCode,
    this.crossDocking = FilterOption.both,
    this.localDelivery = FilterOption.both,
    this.shortTermStorage = FilterOption.both,
    this.longTermStorage = FilterOption.both,
  });

  factory WarehouseFilter.initial() => const WarehouseFilter();

  Map<String, dynamic> toMap() {
    return {
      if (searchQuery != null && searchQuery!.isNotEmpty) 'search': searchQuery,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (province != null && province!.isNotEmpty) 'province': province,
      if (postalCode != null) 'postalCode': postalCode,
      if (crossDocking != FilterOption.both)
        'crossDocking': crossDocking == FilterOption.yes,
      if (localDelivery != FilterOption.both)
        'localDelivery': localDelivery == FilterOption.yes,
      if (shortTermStorage != FilterOption.both)
        'shortTermStorage': shortTermStorage == FilterOption.yes,
      if (longTermStorage != FilterOption.both)
        'longTermStorage': longTermStorage == FilterOption.yes,
    };
  }

  WarehouseFilter copyWith({
    String? searchQuery,
    String? city,
    String? province,
    int? postalCode,
    FilterOption? crossDocking,
    FilterOption? localDelivery,
    FilterOption? shortTermStorage,
    FilterOption? longTermStorage,
  }) {
    return WarehouseFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      crossDocking: crossDocking ?? this.crossDocking,
      localDelivery: localDelivery ?? this.localDelivery,
      shortTermStorage: shortTermStorage ?? this.shortTermStorage,
      longTermStorage: longTermStorage ?? this.longTermStorage,
    );
  }

  @override
  List<Object?> get props => [
    searchQuery,
    city,
    province,
    postalCode,
    crossDocking,
    localDelivery,
    shortTermStorage,
    longTermStorage,
  ];
}