import 'package:flutter_bloc/flutter_bloc.dart';
import 'pos_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  void addItem(CartItem item) {
    final currentItems = List<CartItem>.from(state.items);
    final existingIndex = currentItems.indexWhere((i) => i.drugId == item.drugId && i.batchId == item.batchId);
    
    if (existingIndex >= 0) {
      currentItems[existingIndex] = currentItems[existingIndex].copyWith(
        qty: currentItems[existingIndex].qty + item.qty,
      );
    } else {
      currentItems.add(item);
    }
    emit(state.copyWith(items: currentItems));
  }

  void removeItem(int drugId, int batchId) {
    final currentItems = state.items.where((i) => !(i.drugId == drugId && i.batchId == batchId)).toList();
    emit(state.copyWith(items: currentItems));
  }

  void updateQuantity(int drugId, int batchId, int qty) {
    if (qty <= 0) {
      removeItem(drugId, batchId);
      return;
    }
    final currentItems = state.items.map((i) {
      if (i.drugId == drugId && i.batchId == batchId) {
        return i.copyWith(qty: qty);
      }
      return i;
    }).toList();
    emit(state.copyWith(items: currentItems));
  }

  void updateDiscount(int discount) {
    emit(state.copyWith(discount: discount));
  }

  void setPaymentMethod(String method) {
    emit(state.copyWith(paymentMethod: method));
  }

  void setAmountPaid(int amount) {
    emit(state.copyWith(amountPaid: amount));
  }

  void clear() {
    emit(CartInitial());
  }
}