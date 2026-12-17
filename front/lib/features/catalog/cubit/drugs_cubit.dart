import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';

import 'catalog_state.dart';

/// Drug catalog with generation-guarded pagination and search.
///
/// Every request bumps [_generation]; responses arriving for an older
/// generation (slower earlier page/search) are dropped instead of
/// corrupting the list. Page appends deduplicate by drug id.
class DrugsCubit extends Cubit<DrugsState> {
  final DrugRepository _repository;

  DrugsCubit(this._repository) : super(const DrugsState());

  int _generation = 0;
  CancelToken? _searchCancelToken;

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
          ? _dedupe(response.items)
          : _dedupe([...state.items, ...response.items]);
      emit(
        state.copyWith(
          status: ListStatus.loaded,
          items: items,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
          error: null,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      if (e is NetworkException && e.code == 'CANCELLED') return;
      emit(state.copyWith(status: ListStatus.error, error: userMessageOf(e)));
    }
  }

  /// Staff search replaces the list. Accepts an optional [CancelToken]
  /// so the POS search box can cancel its previous keystroke request;
  /// generation guarding alone already drops stale results.
  Future<void> search(String query, {CancelToken? cancelToken}) async {
    final generation = ++_generation;
    _searchCancelToken?.cancel('superseded');
    final token = cancelToken ?? CancelToken();
    _searchCancelToken = token;
    if (!isClosed) {
      emit(state.copyWith(status: ListStatus.loading, error: null));
    }
    try {
      final response = await _repository.search(query, cancelToken: token);
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          status: ListStatus.loaded,
          items: _dedupe(response.items),
          nextCursor: null,
          hasMore: false,
          error: null,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      if (e is NetworkException && e.code == 'CANCELLED') return;
      emit(state.copyWith(status: ListStatus.error, error: userMessageOf(e)));
    }
  }

  List<Drug> _dedupe(List<Drug> drugs) {
    final seen = <int>{};
    final result = <Drug>[];
    for (final drug in drugs) {
      if (drug.deleted) {
        final index = result.indexWhere((d) => d.id == drug.id);
        if (index >= 0) {
          result.removeAt(index);
          seen.remove(drug.id);
        }
        continue;
      }
      if (seen.add(drug.id)) result.add(drug);
    }
    return result;
  }

  @override
  Future<void> close() {
    _searchCancelToken?.cancel('cubit closed');
    return super.close();
  }
}
