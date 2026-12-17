import 'package:flutter_bloc/flutter_bloc.dart';

import 'pos_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addItem(CartItem item) {
    if (item.qty <= 0) return;
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere(
      (i) => i.drugId == item.drugId && i.batchId == item.batchId,
    );
    if (index >= 0) {
      final existing = items[index];
      items[index] = existing.copyWith(
        qty: existing.qty + item.qty,
        // Latest price wins if the catalog changed between scans.
        unitPriceCents: item.unitPriceCents,
        batchExpiry: item.batchExpiry,
      );
    } else {
      items.add(item);
    }
    _emit(items: items);
  }

  void removeItem(int drugId, int batchId) {
    _emit(
      items: state.items
          .where((i) => !(i.drugId == drugId && i.batchId == batchId))
          .toList(),
    );
  }

  void updateQuantity(int drugId, int batchId, int qty) {
    if (qty <= 0) {
      removeItem(drugId, batchId);
      return;
    }
    _emit(
      items: state.items
          .map(
            (i) => i.drugId == drugId && i.batchId == batchId
                ? i.copyWith(qty: qty)
                : i,
          )
          .toList(),
    );
  }

  void updateDiscount(int discountCents) {
    _emit(discountCents: discountCents.clamp(0, _subtotalOf(state.items)));
  }

  void setPaymentMethod(String method) {
    if (!isClosed) emit(state.copyWith(paymentMethod: method));
  }

  void setAmountPaid(int amountCents) {
    _emit(amountPaidCents: amountCents < 0 ? 0 : amountCents);
  }

  void clear() {
    if (!isClosed) emit(const CartState());
  }

  int _subtotalOf(List<CartItem> items) =>
      items.fold(0, (sum, i) => sum + i.unitPriceCents * i.qty);

  void _emit({
    List<CartItem>? items,
    int? discountCents,
    int? amountPaidCents,
  }) {
    if (isClosed) return;
    final nextItems = items ?? state.items;
    final rawDiscount = discountCents ?? state.discountCents;
    final clamped = rawDiscount.clamp(0, _subtotalOf(nextItems));
    emit(
      state.copyWith(
        items: nextItems,
        discountCents: clamped,
        amountPaidCents: amountPaidCents,
      ),
    );
  }
}
