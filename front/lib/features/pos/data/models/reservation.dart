import 'package:json_annotation/json_annotation.dart';

part 'reservation.g.dart';

enum ReservationStatus {
  pending,
  accepted,
  rejected,
  expired;

  String toJson() => name;
  static ReservationStatus fromJson(String json) {
    switch (json) {
      case 'pending':
        return ReservationStatus.pending;
      case 'accepted':
        return ReservationStatus.accepted;
      case 'rejected':
        return ReservationStatus.rejected;
      case 'expired':
        return ReservationStatus.expired;
      default:
        return ReservationStatus.pending;
    }
  }
}

class ReservationStatusConverter implements JsonConverter<ReservationStatus, String> {
  const ReservationStatusConverter();

  @override
  ReservationStatus fromJson(String json) => ReservationStatus.fromJson(json);

  @override
  String toJson(ReservationStatus object) => object.toJson();
}

@JsonSerializable()
class CreateReservationRequest {
  final int branchId;
  final int drugId;
  final int qty;
  final String? patientName;
  final String? phone;
  final String? externalRef;

  const CreateReservationRequest({
    required this.branchId,
    required this.drugId,
    required this.qty,
    this.patientName,
    this.phone,
    this.externalRef,
  });

  factory CreateReservationRequest.fromJson(Map<String, dynamic> json) => _$CreateReservationRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateReservationRequestToJson(this);

  CreateReservationRequest copyWith({
    int? branchId,
    int? drugId,
    int? qty,
    String? patientName,
    String? phone,
    String? externalRef,
  }) {
    return CreateReservationRequest(
      branchId: branchId ?? this.branchId,
      drugId: drugId ?? this.drugId,
      qty: qty ?? this.qty,
      patientName: patientName ?? this.patientName,
      phone: phone ?? this.phone,
      externalRef: externalRef ?? this.externalRef,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateReservationRequest &&
          runtimeType == other.runtimeType &&
          branchId == other.branchId &&
          drugId == other.drugId &&
          qty == other.qty &&
          patientName == other.patientName &&
          phone == other.phone &&
          externalRef == other.externalRef;

  @override
  int get hashCode => Object.hash(branchId, drugId, qty, patientName, phone, externalRef);

  @override
  String toString() => 'CreateReservationRequest(branchId: $branchId, drugId: $drugId, qty: $qty, patientName: $patientName, phone: $phone, externalRef: $externalRef)';
}

@JsonSerializable()
class Reservation {
  final int id;
  final int pharmacyId;
  final int branchId;
  final int drugId;
  final int qty;
  final int? stockBatchId;
  final int? reservedQty;
  final String? patientName;
  final String? phone;
  final String? externalRef;
  @ReservationStatusConverter()
  final ReservationStatus status;
  final String expiresAt;
  final String? pickupDeadline;
  final String createdAt;
  final String updatedAt;

  const Reservation({
    required this.id,
    required this.pharmacyId,
    required this.branchId,
    required this.drugId,
    required this.qty,
    this.stockBatchId,
    this.reservedQty,
    this.patientName,
    this.phone,
    this.externalRef,
    required this.status,
    required this.expiresAt,
    this.pickupDeadline,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => _$ReservationFromJson(json);
  Map<String, dynamic> toJson() => _$ReservationToJson(this);

  Reservation copyWith({
    int? id,
    int? pharmacyId,
    int? branchId,
    int? drugId,
    int? qty,
    int? stockBatchId,
    int? reservedQty,
    String? patientName,
    String? phone,
    String? externalRef,
    ReservationStatus? status,
    String? expiresAt,
    String? pickupDeadline,
    String? createdAt,
    String? updatedAt,
  }) {
    return Reservation(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      branchId: branchId ?? this.branchId,
      drugId: drugId ?? this.drugId,
      qty: qty ?? this.qty,
      stockBatchId: stockBatchId ?? this.stockBatchId,
      reservedQty: reservedQty ?? this.reservedQty,
      patientName: patientName ?? this.patientName,
      phone: phone ?? this.phone,
      externalRef: externalRef ?? this.externalRef,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      pickupDeadline: pickupDeadline ?? this.pickupDeadline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Reservation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          drugId == other.drugId &&
          qty == other.qty &&
          stockBatchId == other.stockBatchId &&
          reservedQty == other.reservedQty &&
          patientName == other.patientName &&
          phone == other.phone &&
          externalRef == other.externalRef &&
          status == other.status &&
          expiresAt == other.expiresAt &&
          pickupDeadline == other.pickupDeadline &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, branchId, drugId, qty, stockBatchId, reservedQty, patientName, phone, externalRef, status, expiresAt, pickupDeadline, createdAt, updatedAt);

  @override
  String toString() => 'Reservation(id: $id, pharmacyId: $pharmacyId, branchId: $branchId, drugId: $drugId, qty: $qty, stockBatchId: $stockBatchId, reservedQty: $reservedQty, patientName: $patientName, phone: $phone, externalRef: $externalRef, status: $status, expiresAt: $expiresAt, pickupDeadline: $pickupDeadline, createdAt: $createdAt, updatedAt: $updatedAt)';
}

@JsonSerializable()
class PaginatedReservationResponse {
  final List<Reservation> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedReservationResponse({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  factory PaginatedReservationResponse.fromJson(Map<String, dynamic> json) => _$PaginatedReservationResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedReservationResponseToJson(this);

  PaginatedReservationResponse copyWith({
    List<Reservation>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedReservationResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedReservationResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedReservationResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}