import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/catalog/data/repositories/pharma_finder_repository.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';
import 'pharma_finder_state.dart';

class PharmaFinderCubit extends Cubit<PharmaFinderState> {
  final PharmaFinderRepository _pharmaFinderRepository;

  PharmaFinderCubit(this._pharmaFinderRepository) : super(PharmaFinderInitial());

  Future<void> getSearchInsights({int? branchId, int days = 30}) async {
    emit(PharmaFinderLoading());
    try {
      final response = await _pharmaFinderRepository.getSearchInsights(
        branchId: branchId,
        days: days,
      );
      emit(SearchInsightsLoaded(response));
    } catch (e) {
      emit(PharmaFinderError(e.toString()));
    }
  }

  Future<void> onboard(OnboardRequest request) async {
    emit(PharmaFinderLoading());
    try {
      final response = await _pharmaFinderRepository.onboard(request);
      emit(OnboardLoaded(response));
    } catch (e) {
      emit(PharmaFinderError(e.toString()));
    }
  }
}