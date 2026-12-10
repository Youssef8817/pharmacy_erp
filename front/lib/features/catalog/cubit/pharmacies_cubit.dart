import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';
import 'catalog_state.dart';

class PharmaciesCubit extends Cubit<PharmaciesState> {
  final PharmacyRepository _pharmacyRepository;

  PharmaciesCubit(this._pharmacyRepository) : super(PharmaciesInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _pharmacyRepository.list(cursor: cursor);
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

  Future<void> loadById(int id) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _pharmacyRepository.getById(id);
      // Could emit a specific state for detail view
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}