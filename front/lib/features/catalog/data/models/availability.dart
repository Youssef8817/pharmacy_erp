import 'package:json_annotation/json_annotation.dart';

part 'availability.g.dart';

@JsonSerializable()
class AvailabilityState {
  final int pharmacyId;
  final int drugId;
  final String status;
  final double price;
  final String updatedAt;

  const AvailabilityState({
    required this.pharmacyId,
    required this.drugId,
    required this.status,
    required this.price,
    required this.updatedAt,
  });

  factory AvailabilityState.fromJson(Map<String, dynamic> json) => _$AvailabilityStateFromJson(json);
  Map<String, dynamic> toJson() => _$AvailabilityStateToJson(this);

  AvailabilityState copyWith({
    int? pharmacyId,
    int? drugId,
    String? status,
    double? price,
    String? updatedAt,
  }) {
    return AvailabilityState(
      pharmacyId: pharmacyId ?? this.pharmacyId,
      drugId: drugId ?? this.drugId,
      status: status ?? this.status,
      price: price ?? this.price,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvailabilityState &&
          runtimeType == other.runtimeType &&
          pharmacyId == other.pharmacyId &&
          drugId == other.drugId &&
          status == other.status &&
          price == other.price &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(pharmacyId, drugId, status, price, updatedAt);

  @override
  String toString() => 'AvailabilityState(pharmacyId: $pharmacyId, drugId: $drugId, status: $status, price: $price, updatedAt: $updatedAt)';
}

@JsonSerializable()
class PaginatedAvailabilityResponse {
  final List<AvailabilityState> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedAvailabilityResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedAvailabilityResponse.fromJson(Map<String, dynamic> json) => _$PaginatedAvailabilityResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedAvailabilityResponseToJson(this);

  PaginatedAvailabilityResponse copyWith({
    List<AvailabilityState>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedAvailabilityResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedAvailabilityResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedAvailabilityResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}