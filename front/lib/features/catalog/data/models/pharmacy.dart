import 'package:front/core/json_helpers.dart';

/// Pharmacy as returned by the public feed (`/public/v1/pharmacies`) and
/// nested under `/v1/me`. All fields are optional on the wire.
class Pharmacy {
  final int id;
  final String name;
  final String? address;
  final double? lat;
  final double? lng;
  final String? phone;
  final bool is24h;
  final bool isPublished;
  final String? lastActivityAt;
  final String? updatedAt;

  const Pharmacy({
    required this.id,
    required this.name,
    this.address,
    this.lat,
    this.lng,
    this.phone,
    this.is24h = false,
    this.isPublished = false,
    this.lastActivityAt,
    this.updatedAt,
  });

  factory Pharmacy.fromJson(Map<String, dynamic> json) {
    return Pharmacy(
      id: asIntOr(json['id'], 0),
      name: asStringOr(json['name'], ''),
      address: asString(json['address']),
      lat: asDouble(json['lat']),
      lng: asDouble(json['lng']),
      phone: asString(json['phone']),
      is24h: asBool(json['is_24h']),
      isPublished: asBool(json['is_published']),
      lastActivityAt: asString(json['last_activity_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'lat': lat,
    'lng': lng,
    'phone': phone,
    'is_24h': is24h,
    'is_published': isPublished,
    'last_activity_at': lastActivityAt,
    'updated_at': updatedAt,
  };

  Pharmacy copyWith({
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    bool? is24h,
    bool? isPublished,
    String? lastActivityAt,
    String? updatedAt,
  }) {
    return Pharmacy(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      is24h: is24h ?? this.is24h,
      isPublished: isPublished ?? this.isPublished,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pharmacy &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          address == other.address &&
          lat == other.lat &&
          lng == other.lng &&
          phone == other.phone &&
          is24h == other.is24h &&
          isPublished == other.isPublished &&
          lastActivityAt == other.lastActivityAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    address,
    lat,
    lng,
    phone,
    is24h,
    isPublished,
    lastActivityAt,
    updatedAt,
  );

  @override
  String toString() => 'Pharmacy(id: $id, name: $name)';
}

class PaginatedPharmacyResponse {
  final List<Pharmacy> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedPharmacyResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedPharmacyResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedPharmacyResponse(
      items: asList(json['items'], Pharmacy.fromJson),
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']),
    );
  }
}
