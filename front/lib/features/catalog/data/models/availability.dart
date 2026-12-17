import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// One row of `GET /public/v1/availability/changes`.
class AvailabilityState {
  final int pharmacyId;
  final int? branchId;
  final int drugId;
  final String status;
  final double? price;
  final bool isPublished;
  final String? updatedAt;

  const AvailabilityState({
    required this.pharmacyId,
    this.branchId,
    required this.drugId,
    required this.status,
    this.price,
    this.isPublished = false,
    this.updatedAt,
  });

  factory AvailabilityState.fromJson(Map<String, dynamic> json) {
    return AvailabilityState(
      pharmacyId: asIntOr(json['pharmacy_id'], 0),
      branchId: asInt(json['branch_id']),
      drugId: asIntOr(json['drug_id'], 0),
      status: asStringOr(json['status'], ''),
      price: asDouble(json['price']),
      isPublished: asBool(json['is_published']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'pharmacy_id': pharmacyId,
    'branch_id': branchId,
    'drug_id': drugId,
    'status': status,
    'price': price,
    'is_published': isPublished,
    'updated_at': updatedAt,
  };

  AvailabilityState copyWith({
    int? pharmacyId,
    int? branchId,
    int? drugId,
    String? status,
    double? price,
    bool? isPublished,
    String? updatedAt,
  }) {
    return AvailabilityState(
      pharmacyId: pharmacyId ?? this.pharmacyId,
      branchId: branchId ?? this.branchId,
      drugId: drugId ?? this.drugId,
      status: status ?? this.status,
      price: price ?? this.price,
      isPublished: isPublished ?? this.isPublished,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvailabilityState &&
          runtimeType == other.runtimeType &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          drugId == other.drugId &&
          status == other.status &&
          price == other.price &&
          isPublished == other.isPublished &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    pharmacyId,
    branchId,
    drugId,
    status,
    price,
    isPublished,
    updatedAt,
  );

  @override
  String toString() =>
      'AvailabilityState(pharmacyId: $pharmacyId, drugId: $drugId, status: $status, price: $price)';
}

class PaginatedAvailabilityResponse {
  final List<AvailabilityState> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedAvailabilityResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedAvailabilityResponse(
      items: asList(json['items'], AvailabilityState.fromJson),
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedAvailabilityResponse &&
          runtimeType == other.runtimeType &&
          const ListEquality<AvailabilityState>().equals(items, other.items) &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(Object.hashAll(items), nextCursor, hasMore);
}
