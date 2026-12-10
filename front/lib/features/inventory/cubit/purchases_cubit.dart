import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/inventory/data/repositories/purchase_repository.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'inventory_state.dart';

class PurchasesCubit extends Cubit<PurchasesState> {
  final PurchaseRepository _purchaseRepository;

  PurchasesCubit(this._purchaseRepository) : super(PurchasesInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(PurchasesLoading());
    }
    try {
      final response = await _purchaseRepository.list(cursor: cursor);
      if (cursor == null) {
        emit(PurchasesLoaded(
          items: response.items,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
        ));
      } else {
        final currentState = state;
        if (currentState is PurchasesLoaded) {
          emit(PurchasesLoaded(
            items: [...currentState.items, ...response.items],
            nextCursor: response.nextCursor,
            hasMore: response.hasMore,
          ));
        }
      }
    } catch (e) {
      emit(PurchasesError(e.toString()));
    }
  }

  Future<void> create(CreatePurchaseRequest request) async {
    try {
      await _purchaseRepository.create(request);
      await load();
    } catch (e) {
      emit(PurchasesError(e.toString()));
    }
  }

  Future<void> receive(int id, ReceivePurchaseRequest request) async {
    try {
      await _purchaseRepository.receive(id, request);
      await load();
    } catch (e) {
      emit(PurchasesError(e.toString()));
    }
  }
}