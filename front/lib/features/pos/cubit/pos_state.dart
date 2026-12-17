import 'package:equatable/equatable.dart';
import 'package:front/features/pos/data/models/reservation.dart';
import 'package:front/features/pos/data/models/sale.dart';

enum SalesStatus { initial, loading, loaded, error, queuedOffline }

class SalesState extends Equatable {
  final SalesStatus status;
  final Sale? sale;
  final String? errorMessage;
  final Object? error;

  const SalesState({
    this.status = SalesStatus.initial,
    this.sale,
    this.errorMessage,
    this.error,
  });

  SalesState copyWith({
    SalesStatus? status,
    Sale? sale,
    String? errorMessage,
    Object? error,
  }) {
    return SalesState(
      status: status ?? this.status,
      sale: sale ?? this.sale,
      errorMessage: errorMessage ?? this.errorMessage,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, sale, errorMessage];
}

/// One cart line. Money is integer minor units (piasters) end-to-end;
/// conversion from the drug's decimal price happens once, at add time.
class CartItem extends Equatable {
  final int drugId;
  final String drugNameAr;
  final String? drugNameEn;
  final int qty;
  final int unitPriceCents;
  final int discountCents;
  final int batchId;
  final String batchExpiry;

  const CartItem({
    required this.drugId,
    required this.drugNameAr,
    this.drugNameEn,
    required this.qty,
    required this.unitPriceCents,
    this.discountCents = 0,
    required this.batchId,
    required this.batchExpiry,
  });

  int get lineTotal => (unitPriceCents * qty) - discountCents;

  CartItem copyWith({
    int? qty,
    int? unitPriceCents,
    int? discountCents,
    int? batchId,
    String? batchExpiry,
  }) {
    return CartItem(
      drugId: drugId,
      drugNameAr: drugNameAr,
      drugNameEn: drugNameEn,
      qty: qty ?? this.qty,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      discountCents: discountCents ?? this.discountCents,
      batchId: batchId ?? this.batchId,
      batchExpiry: batchExpiry ?? this.batchExpiry,
    );
  }

  @override
  List<Object?> get props => [
    drugId,
    drugNameAr,
    drugNameEn,
    qty,
    unitPriceCents,
    discountCents,
    batchId,
    batchExpiry,
  ];
}

class CartState extends Equatable {
  final List<CartItem> items;

  /// Global discount in minor units, clamped to `[0, subtotal]`.
  final int discountCents;
  final String paymentMethod;
  final int amountPaidCents;

  const CartState({
    this.items = const [],
    this.discountCents = 0,
    this.paymentMethod = 'cash',
    this.amountPaidCents = 0,
  });

  int get subtotal =>
      items.fold(0, (sum, item) => sum + item.unitPriceCents * item.qty);

  int get lineDiscounts =>
      items.fold(0, (sum, item) => sum + item.discountCents);

  int get effectiveDiscount {
    final raw = discountCents + lineDiscounts;
    if (raw < 0) return 0;
    return raw > subtotal ? subtotal : raw;
  }

  int get total => subtotal - effectiveDiscount;

  int get change => amountPaidCents - total;

  bool get canPay => items.isNotEmpty && total >= 0 && amountPaidCents >= total;

  CartState copyWith({
    List<CartItem>? items,
    int? discountCents,
    String? paymentMethod,
    int? amountPaidCents,
  }) {
    return CartState(
      items: items ?? this.items,
      discountCents: discountCents ?? this.discountCents,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountPaidCents: amountPaidCents ?? this.amountPaidCents,
    );
  }

  @override
  List<Object?> get props => [
    items,
    discountCents,
    paymentMethod,
    amountPaidCents,
  ];
}

enum ReservationLookupStatus { initial, loading, loaded, error }

class ReservationsState extends Equatable {
  final ReservationLookupStatus status;
  final Reservation? reservation;
  final String? error;

  const ReservationsState({
    this.status = ReservationLookupStatus.initial,
    this.reservation,
    this.error,
  });

  @override
  List<Object?> get props => [status, reservation, error];
}
