import 'package:json_annotation/json_annotation.dart';

part 'pharmacy.g.dart';

@JsonSerializable()
class Pharmacy {
  final int id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String? phone;
  final bool is24h;
  final Map<String, List<String>> workingHours;
  final bool isPublished;
  final String? lastActivityAt;

  const Pharmacy({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.phone,
    required this.is24h,
    required this.workingHours,
    required this.isPublished,
    this.lastActivityAt,
  });

  factory Pharmacy.fromJson(Map<String, dynamic> json) => _$PharmacyFromJson(json);
  Map<String, dynamic> toJson() => _$PharmacyToJson(this);

  Pharmacy copyWith({
    int? id,
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    bool? is24h,
    Map<String, List<String>>? workingHours,
    bool? isPublished,
    String? lastActivityAt,
  }) {
    return Pharmacy(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      is24h: is24h ?? this.is24h,
      workingHours: workingHours ?? this.workingHours,
      isPublished: isPublished ?? this.isPublished,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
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
          workingHours == other.workingHours &&
          isPublished == other.isPublished &&
          lastActivityAt == other.lastActivityAt;

  @override
  int get hashCode => Object.hash(id, name, address, lat, lng, phone, is24h, workingHours, isPublished, lastActivityAt);

  @override
  String toString() => 'Pharmacy(id: $id, name: $name, address: $address, lat: $lat, lng: $lng, phone: $phone, is24h: $is24h, workingHours: $workingHours, isPublished: $isPublished, lastActivityAt: $lastActivityAt)';
}

@JsonSerializable()
class PharmacyWorkingHours {
  final List<String> sat;
  final List<String> sun;
  final List<String> mon;
  final List<String> tue;
  final List<String> wed;
  final List<String> thu;
  final List<String> fri;

  const PharmacyWorkingHours({
    required this.sat,
    required this.sun,
    required this.mon,
    required this.tue,
    required this.wed,
    required this.thu,
    required this.fri,
  });

  factory PharmacyWorkingHours.fromJson(Map<String, dynamic> json) => _$PharmacyWorkingHoursFromJson(json);
  Map<String, dynamic> toJson() => _$PharmacyWorkingHoursToJson(this);

  PharmacyWorkingHours copyWith({
    List<String>? sat,
    List<String>? sun,
    List<String>? mon,
    List<String>? tue,
    List<String>? wed,
    List<String>? thu,
    List<String>? fri,
  }) {
    return PharmacyWorkingHours(
      sat: sat ?? this.sat,
      sun: sun ?? this.sun,
      mon: mon ?? this.mon,
      tue: tue ?? this.tue,
      wed: wed ?? this.wed,
      thu: thu ?? this.thu,
      fri: fri ?? this.fri,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PharmacyWorkingHours &&
          runtimeType == other.runtimeType &&
          sat == other.sat &&
          sun == other.sun &&
          mon == other.mon &&
          tue == other.tue &&
          wed == other.wed &&
          thu == other.thu &&
          fri == other.fri;

  @override
  int get hashCode => Object.hash(sat, sun, mon, tue, wed, thu, fri);

  @override
  String toString() => 'PharmacyWorkingHours(sat: $sat, sun: $sun, mon: $mon, tue: $tue, wed: $wed, thu: $thu, fri: $fri)';
}

@JsonSerializable()
class PaginatedPharmacyResponse {
  final List<Pharmacy> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedPharmacyResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedPharmacyResponse.fromJson(Map<String, dynamic> json) => _$PaginatedPharmacyResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedPharmacyResponseToJson(this);

  PaginatedPharmacyResponse copyWith({
    List<Pharmacy>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedPharmacyResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedPharmacyResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedPharmacyResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}