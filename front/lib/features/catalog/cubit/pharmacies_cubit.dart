import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';

import 'catalog_state.dart';

class PharmaciesCubit extends Cubit<PharmaciesState> {
  final PharmacyRepository _repository;

  PharmaciesCubit(this._repository) : super(const PharmaciesState());

  int _generation = 0;

  Future<void> load({String? cursor}) async {
    final generation = ++_generation;
    final isRefresh = cursor == null;
    if (!isClosed) {
      emit(
        state.copyWith(
          status: isRefresh ? ListStatus.loading : state.status,
          error: null,
        ),
      );
    }
    try {
      final response = await _repository.list(cursor: cursor);
      if (isClosed || generation != _generation) return;
      final items = isRefresh
          ? response.items
          : [...state.items, ...response.items];
      final seen = <int>{};
      final deduped = items.where((p) => seen.add(p.id)).toList();
      emit(
        state.copyWith(
          status: ListStatus.loaded,
          items: deduped,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
          error: null,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(status: ListStatus.error, error: userMessageOf(e)));
    }
  }
}
