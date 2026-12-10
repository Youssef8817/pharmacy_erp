import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/providers.dart';
import '../data/models/sale.dart';
import '../data/models/reservation.dart';
import '../data/repositories/sale_repository.dart';
import '../data/repositories/reservation_repository.dart';

// ignore_for_file: extends_non_class, undefined_function, undefined_identifier, extra_positional_arguments

class SalesState {
  final List<Sale> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  SalesState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  SalesState copyWith({
    List<Sale>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return SalesState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class CartItem {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int qty;
  final int unitPrice; // in cents
  final int discount; // in cents
  final int batchId;
  final String batchExpiry;

  CartItem({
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
}

class CartState {
  final List<CartItem> items;
  final int discount; // in cents
  final String paymentMethod;
  final int amountPaid; // in cents

  CartState({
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
}

class ReservationsState {
  final List<Reservation> items;
  final bool isLoading;
  final String? error;

  ReservationsState({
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
}

class SalesNotifier extends StateNotifier<SalesState> {
  final SaleRepository _repository;

  SalesNotifier(this._repository) : super(SalesState());

  Future<void> load({bool refresh = false, String? startDate, String? endDate}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor, startDate: startDate, endDate: endDate);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Sale> create(CreateSaleRequest request) async {
    return _repository.create(request);
  }

  Future<Sale> voidSale(int id) async {
    return _repository.voidSale(id);
  }

  Future<Sale> refund(int id, {int? qty, String? reason}) async {
    return _repository.refund(id, qty: qty, reason: reason);
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState());

  void addItem(CartItem item) {
    final existingIndex = state.items.indexWhere((i) => i.drugId == item.drugId && i.batchId == item.batchId);
    if (existingIndex >= 0) {
      final updated = state.items[existingIndex].copyWith(qty: state.items[existingIndex].qty + item.qty);
      final newItems = [...state.items];
      newItems[existingIndex] = updated;
      state = state.copyWith(items: newItems);
    } else {
      state = state.copyWith(items: [...state.items, item]);
    }
  }

  void removeItem(int drugId, int batchId) {
    state = state.copyWith(items: state.items.where((i) => !(i.drugId == drugId && i.batchId == batchId)).toList());
  }

  void updateQty(int drugId, int batchId, int qty) {
    if (qty <= 0) {
      removeItem(drugId, batchId);
      return;
    }
    final index = state.items.indexWhere((i) => i.drugId == drugId && i.batchId == batchId);
    if (index >= 0) {
      final newItems = [...state.items];
      newItems[index] = state.items[index].copyWith(qty: qty);
      state = state.copyWith(items: newItems);
    }
  }

  void updateDiscount(int drugId, int batchId, int discount) {
    final index = state.items.indexWhere((i) => i.drugId == drugId && i.batchId == batchId);
    if (index >= 0) {
      final item = state.items[index];
      final maxDiscount = item.unitPrice * item.qty;
      final clampedDiscount = discount.clamp(0, maxDiscount);
      final newItems = [...state.items];
      newItems[index] = item.copyWith(discount: clampedDiscount);
      state = state.copyWith(items: newItems);
    }
  }

  void setGlobalDiscount(int discount) {
    final clampedDiscount = discount.clamp(0, state.subtotal);
    state = state.copyWith(discount: clampedDiscount);
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  void setAmountPaid(int amount) {
    state = state.copyWith(amountPaid: amount);
  }

  void clear() {
    state = CartState();
  }
}

class ReservationsNotifier extends StateNotifier<ReservationsState> {
  final ReservationRepository _repository;

  ReservationsNotifier(this._repository) : super(ReservationsState());

  Future<Reservation> create(CreateReservationRequest request) async {
    state = state.copyWith(isLoading: true);
    try {
      final reservation = await _repository.create(request);
      state = state.copyWith(items: [...state.items, reservation], isLoading: false);
      return reservation;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<Reservation> accept(int id) async {
    state = state.copyWith(isLoading: true);
    try {
      final reservation = await _repository.accept(id);
      state = state.copyWith(
        items: state.items.map((r) => r.id == id ? reservation : r).toList(),
        isLoading: false,
      );
      return reservation;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<Reservation> reject(int id, {String? reason}) async {
    state = state.copyWith(isLoading: true);
    try {
      final reservation = await _repository.reject(id, reason: reason);
      state = state.copyWith(
        items: state.items.map((r) => r.id == id ? reservation : r).toList(),
        isLoading: false,
      );
      return reservation;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final salesProvider = StateNotifierProvider<SalesNotifier, SalesState>((ref) {
  return SalesNotifier(ref.watch(saleRepositoryProvider));
});

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

final reservationsProvider = StateNotifierProvider<ReservationsNotifier, ReservationsState>((ref) {
  return ReservationsNotifier(ref.watch(reservationRepositoryProvider));
});