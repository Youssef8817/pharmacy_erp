import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';

import 'catalog_state.dart';

class AvailabilityCubit extends Cubit<AvailabilityListState> {
  final AvailabilityRepository _repository;

  AvailabilityCubit(this._repository) : super(const AvailabilityListState());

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
      final response = await _repository.changes(cursor: cursor);
      if (isClosed || generation != _generation) return;
      final merged = isRefresh
          ? response.items
          : [...state.items, ...response.items];
      emit(
        state.copyWith(
          status: ListStatus.loaded,
          items: _latestByDrugBranch(merged),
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

  List<AvailabilityState> _latestByDrugBranch(List<AvailabilityState> items) {
    final byKey = <String, AvailabilityState>{};
    for (final item in items) {
      byKey['${item.pharmacyId}:${item.branchId}:${item.drugId}'] = item;
    }
    return byKey.values.toList(growable: false);
  }
}
