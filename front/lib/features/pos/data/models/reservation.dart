import 'package:front/core/json_helpers.dart';

enum ReservationStatus {
  pending,
  accepted,
  rejected,
  expired,
  unknown;

  static ReservationStatus fromWire(dynamic value) {
    switch (asString(value)) {
      case 'pending':
        return ReservationStatus.pending;
      case 'accepted':
        return ReservationStatus.accepted;
      case 'rejected':
        return ReservationStatus.rejected;
      case 'expired':
        return ReservationStatus.expired;
      default:
        return ReservationStatus.unknown;
    }
  }

  String get wireName => name == 'unknown' ? '' : name;
}

/// Reservation as returned by staff `GET /v1/reservations/{id}` (full
/// record) or the public polling endpoint (subset). Patient fields are
/// absent in the public shape and parse as null.
class Reservation {
  final int id;
  final int? pharmacyId;
  final int? branchId;
  final int drugId;
  final int qty;
  final String? patientName;
  final String? phone;
  final String? externalRef;
  final ReservationStatus status;
  final String? expiresAt;
  final String? pickupDeadline;
  final String? createdAt;
  final String? updatedAt;

  const Reservation({
    required this.id,
    this.pharmacyId,
    this.branchId,
    required this.drugId,
    required this.qty,
    this.patientName,
    this.phone,
    this.externalRef,
    required this.status,
    this.expiresAt,
    this.pickupDeadline,
    this.createdAt,
    this.updatedAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: asIntOr(json['id'], 0),
      pharmacyId: asInt(json['pharmacy_id']),
      branchId: asInt(json['branch_id']),
      drugId: asIntOr(json['drug_id'], 0),
      qty: asIntOr(json['qty'], 0),
      patientName: asString(json['patient_name']),
      phone: asString(json['phone']),
      externalRef: asString(json['external_ref']),
      status: ReservationStatus.fromWire(json['status']),
      expiresAt: asString(json['expires_at']),
      pickupDeadline: asString(json['pickup_deadline']),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pharmacy_id': pharmacyId,
    'branch_id': branchId,
    'drug_id': drugId,
    'qty': qty,
    'patient_name': patientName,
    'phone': phone,
    'external_ref': externalRef,
    'status': status.wireName,
    'expires_at': expiresAt,
    'pickup_deadline': pickupDeadline,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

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
          patientName == other.patientName &&
          phone == other.phone &&
          externalRef == other.externalRef &&
          status == other.status &&
          expiresAt == other.expiresAt &&
          pickupDeadline == other.pickupDeadline &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    pharmacyId,
    branchId,
    drugId,
    qty,
    patientName,
    phone,
    externalRef,
    status,
    expiresAt,
    pickupDeadline,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'Reservation(id: $id, drugId: $drugId, qty: $qty, status: ${status.name})';
}
