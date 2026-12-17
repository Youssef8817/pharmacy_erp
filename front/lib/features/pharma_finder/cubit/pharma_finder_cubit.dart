import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/catalog/data/repositories/pharma_finder_repository.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

import 'pharma_finder_state.dart';

class PharmaFinderCubit extends Cubit<PharmaFinderState> {
  final PharmaFinderRepository _repository;

  PharmaFinderCubit(this._repository) : super(const PharmaFinderState());

  int _generation = 0;

  Future<void> getSearchInsights({int days = 30, int? branchId}) async {
    final generation = ++_generation;
    if (!isClosed) {
      emit(const PharmaFinderState(status: InsightsStatus.loading));
    }
    try {
      final response = await _repository.searchInsights(
        days: days,
        branchId: branchId,
      );
      if (isClosed || generation != _generation) return;
      emit(
        PharmaFinderState(status: InsightsStatus.loaded, response: response),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(
        PharmaFinderState(
          status: InsightsStatus.error,
          error: userMessageOf(e),
        ),
      );
    }
  }

  Future<Map<String, dynamic>> onboard(OnboardRequest request) =>
      _repository.onboard(request);
}
