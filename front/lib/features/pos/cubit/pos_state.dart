import 'package:equatable/equatable.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/models/reservation.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {}

class SalesLoading extends SalesState {}

class SalesLoaded extends SalesState {
  final List<Sale> items;
  final String? nextCursor;
  final bool hasMore;

  const SalesLoaded({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [items, nextCursor, hasMore];
}

class SalesError extends SalesState {
  final String message;

  const SalesError(this.message);

  @override
  List<Object?> get props => [message];
}

class CartItem extends Equatable {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int qty;
  final int unitPrice;
  final int discount;
  final int batchId;
  final String batchExpiry;

  const CartItem({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.qty,
    required this.unitPrice,
    this.discount = 0,
    required this.batchId,
    required this.batchExpiry,
  });

  int get lineTotal => (unitPrice * qty) - discount;

  CartItem copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? qty,
    int? unitPrice,
    int? discount,
    int? batchId,
    String? batchExpiry,
  }) {
    return CartItem(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      batchId: batchId ?? this.batchId,
      batchExpiry: batchExpiry ?? this.batchExpiry,
    );
  }

  @override
  List<Object?> get props => [drugId, drugNameAr, drugNameEn, qty, unitPrice, discount, batchId, batchExpiry];
}

class CartState extends Equatable {
  final List<CartItem> items;
  final int discount;
  final String paymentMethod;
  final int amountPaid;

  const CartState({
    this.items = const [],
    this.discount = 0,
    this.paymentMethod = 'cash',
    this.amountPaid = 0,
  });

  int get subtotal => items.fold(0, (sum, item) => sum + item.unitPrice * item.qty);
  int get totalDiscount => items.fold(0, (sum, item) => sum + item.discount) + discount;
  int get tax => 0;
  int get total => subtotal - totalDiscount + tax;
  int get change => amountPaid - total;

  CartState copyWith({
    List<CartItem>? items,
    int? discount,
    String? paymentMethod,
    int? amountPaid,
  }) {
    return CartState(
      items: items ?? this.items,
      discount: discount ?? this.discount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountPaid: amountPaid ?? this.amountPaid,
    );
  }

  @override
  List<Object?> get props => [items, discount, paymentMethod, amountPaid];
}

class CartInitial extends CartState {}

class ReservationsState extends Equatable {
  final List<Reservation> items;
  final bool isLoading;
  final String? error;

  const ReservationsState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  ReservationsState copyWith({
    List<Reservation>? items,
    bool? isLoading,
    String? error,
  }) {
    return ReservationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error];
}

class ReservationsInitial extends ReservationsState {}