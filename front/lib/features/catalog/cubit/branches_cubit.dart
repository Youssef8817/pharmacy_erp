import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/catalog/data/repositories/branch_repository.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'catalog_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  final BranchRepository _branchRepository;

  BranchesCubit(this._branchRepository) : super(BranchesInitial());

  Future<void> load({String? cursor}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _branchRepository.list(cursor: cursor);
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

  Future<void> create(Branch branch) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _branchRepository.create(branch);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> update(int id, Branch branch) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _branchRepository.update(id, branch);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> delete(int id) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _branchRepository.delete(id);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> generateApiKey(int id) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _branchRepository.generateApiKey(id);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<SyncStatus> getSyncStatus(int id) async {
    return await _branchRepository.getSyncStatus(id);
  }
}