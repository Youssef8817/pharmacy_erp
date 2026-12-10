import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/inventory/data/repositories/stock_batch_repository.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'inventory_state.dart';

class StockBatchesCubit extends Cubit<StockBatchesState> {
  final StockBatchRepository _stockBatchRepository;

  StockBatchesCubit(this._stockBatchRepository) : super(StockBatchesInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _stockBatchRepository.list(cursor: cursor);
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

  Future<void> fefoPick(FefoPickRequest request) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _stockBatchRepository.fefoPick(request);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}