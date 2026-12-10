// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateReservationRequest _$CreateReservationRequestFromJson(
  Map<String, dynamic> json,
) => CreateReservationRequest(
  branchId: (json['branchId'] as num).toInt(),
  drugId: (json['drugId'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  patientName: json['patientName'] as String?,
  phone: json['phone'] as String?,
  externalRef: json['externalRef'] as String?,
);

Map<String, dynamic> _$CreateReservationRequestToJson(
  CreateReservationRequest instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'drugId': instance.drugId,
  'qty': instance.qty,
  'patientName': instance.patientName,
  'phone': instance.phone,
  'externalRef': instance.externalRef,
};

Reservation _$ReservationFromJson(Map<String, dynamic> json) => Reservation(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  branchId: (json['branchId'] as num).toInt(),
  drugId: (json['drugId'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  stockBatchId: (json['stockBatchId'] as num?)?.toInt(),
  reservedQty: (json['reservedQty'] as num?)?.toInt(),
  patientName: json['patientName'] as String?,
  phone: json['phone'] as String?,
  externalRef: json['externalRef'] as String?,
  status: const ReservationStatusConverter().fromJson(json['status'] as String),
  expiresAt: json['expiresAt'] as String,
  pickupDeadline: json['pickupDeadline'] as String?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$ReservationToJson(Reservation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pharmacyId': instance.pharmacyId,
      'branchId': instance.branchId,
      'drugId': instance.drugId,
      'qty': instance.qty,
      'stockBatchId': instance.stockBatchId,
      'reservedQty': instance.reservedQty,
      'patientName': instance.patientName,
      'phone': instance.phone,
      'externalRef': instance.externalRef,
      'status': const ReservationStatusConverter().toJson(instance.status),
      'expiresAt': instance.expiresAt,
      'pickupDeadline': instance.pickupDeadline,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

PaginatedReservationResponse _$PaginatedReservationResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedReservationResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Reservation.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool? ?? false,
);

Map<String, dynamic> _$PaginatedReservationResponseToJson(
  PaginatedReservationResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
