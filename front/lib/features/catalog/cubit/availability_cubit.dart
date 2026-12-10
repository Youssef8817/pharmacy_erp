import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'catalog_state.dart';

class AvailabilityCubit extends Cubit<AvailabilityCubitState> {
  final AvailabilityRepository _availabilityRepository;

  AvailabilityCubit(this._availabilityRepository) : super(AvailabilityCubitInitial());

  Future<void> loadChanges({String? cursor, int limit = 500}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _availabilityRepository.changes(cursor: cursor, limit: limit);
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
}