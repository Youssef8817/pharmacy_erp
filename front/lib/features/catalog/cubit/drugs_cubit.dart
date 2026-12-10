import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'catalog_state.dart';

class DrugsCubit extends Cubit<DrugsState> {
  final DrugRepository _drugRepository;

  DrugsCubit(this._drugRepository) : super(DrugsInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(DrugsLoading());
    }
    try {
      final response = await _drugRepository.list(cursor: cursor);
      if (cursor == null) {
        emit(DrugsLoaded(
          items: response.items,
          nextCursor: response.nextCursor,
          hasMore: response.hasMore,
        ));
      } else {
        final currentState = state;
        if (currentState is DrugsLoaded) {
          emit(DrugsLoaded(
            items: [...currentState.items, ...response.items],
            nextCursor: response.nextCursor,
            hasMore: response.hasMore,
          ));
        }
      }
    } catch (e) {
      emit(DrugsError(e.toString()));
    }
  }

  Future<void> search(String query) async {
    emit(DrugsLoading());
    try {
      final response = await _drugRepository.search(query);
      emit(DrugsLoaded(
        items: response.items,
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
      ));
    } catch (e) {
      emit(DrugsError(e.toString()));
    }
  }

  Future<void> loadById(int id) async {
    emit(DrugsLoading());
    try {
      final drug = await _drugRepository.getById(id);
      // This could be used for detail view
    } catch (e) {
      emit(DrugsError(e.toString()));
    }
  }
}