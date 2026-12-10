import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';
import 'inventory_state.dart';

class StockAdjustmentsCubit extends Cubit<StockAdjustmentsState> {
  final StockAdjustmentRepository _stockAdjustmentRepository;

  StockAdjustmentsCubit(this._stockAdjustmentRepository) : super(StockAdjustmentsInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _stockAdjustmentRepository.list(cursor: cursor);
      if (cursor == null) {
        emit(state.copyWith(
          items: response.items,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
          isLoading: false,
        ));
      } else {
        emit(state.copyWith(
          items: [...state.items, ...response.items],
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
          isLoading: false,
        ));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> create(CreateStockAdjustmentRequest request) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _stockAdjustmentRepository.create(request);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}