import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/catalog/data/repositories/branch_repository.dart';

import 'catalog_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  final BranchRepository _repository;

  BranchesCubit(this._repository) : super(const BranchesState());

  Future<void> load() async {
    if (!isClosed) {
      emit(state.copyWith(status: ListStatus.loading, error: null));
    }
    try {
      final items = await _repository.list();
      if (isClosed) return;
      emit(
        state.copyWith(status: ListStatus.loaded, items: items, error: null),
      );
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: ListStatus.error, error: userMessageOf(e)));
    }
  }

  Future<Branch> create(Branch branch) async {
    final created = await _repository.create(branch);
    await load();
    return created;
  }

  Future<Branch> update(Branch branch) async {
    final updated = await _repository.update(branch.id, branch);
    await load();
    return updated;
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await load();
  }

  Future<String> generateApiKey(int id) => _repository.generateApiKey(id);

  Future<SyncStatus> getSyncStatus(int branchId) async {
    final status = await _repository.getSyncStatus(branchId);
    if (!isClosed) {
      emit(state.copyWith(syncStatus: status, error: null));
    }
    return status;
  }
}
