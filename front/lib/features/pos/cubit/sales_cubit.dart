import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'pos_state.dart';

class SalesCubit extends Cubit<SalesState> {
  final SaleRepository _saleRepository;

  SalesCubit(this._saleRepository) : super(SalesInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(SalesLoading());
    }
    try {
      final response = await _saleRepository.list(cursor: cursor);
      if (cursor == null) {
        emit(SalesLoaded(
          items: response.items,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
        ));
      } else {
        final currentState = state;
        if (currentState is SalesLoaded) {
          emit(SalesLoaded(
            items: [...currentState.items, ...response.items],
            nextCursor: response.nextCursor,
            hasMore: response.hasMore,
          ));
        }
      }
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> create(CreateSaleRequest request) async {
    try {
      await _saleRepository.create(request);
      await load();
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }
}