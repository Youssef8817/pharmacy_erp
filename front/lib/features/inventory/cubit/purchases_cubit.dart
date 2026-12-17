import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'package:front/features/inventory/data/repositories/purchase_repository.dart';

import 'inventory_state.dart';

/// Purchase creation only — the backend exposes no list/receive workflow.
class PurchasesCubit extends Cubit<PurchasesState> {
  final PurchaseRepository _repository;

  PurchasesCubit(this._repository) : super(const PurchasesState());

  Future<Purchase> create(CreatePurchaseRequest request) async {
    if (!isClosed) emit(state.copyWith(isLoading: true, error: null));
    try {
      final purchase = await _repository.create(request);
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, lastCreated: purchase));
      }
      return purchase;
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, error: userMessageOf(e)));
      }
      rethrow;
    }
  }
}
