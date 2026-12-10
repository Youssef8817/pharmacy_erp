import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/pos/data/repositories/reservation_repository.dart';
import 'package:front/features/pos/data/models/reservation.dart';
import 'pos_state.dart';

class ReservationsCubit extends Cubit<ReservationsState> {
  final ReservationRepository _reservationRepository;

  ReservationsCubit(this._reservationRepository) : super(ReservationsInitial());

  Future<void> load({int? branchId, String? cursor}) async {
    if (cursor == null) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final response = await _reservationRepository.list(branchId: branchId, cursor: cursor);
      if (cursor == null) {
        emit(state.copyWith(
          items: response.items,
          isLoading: false,
        ));
      } else {
        emit(state.copyWith(
          items: [...state.items, ...response.items],
          isLoading: false,
        ));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> create(CreateReservationRequest request) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _reservationRepository.create(request);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> accept(int id) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _reservationRepository.accept(id);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> reject(int id, {String? reason}) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _reservationRepository.reject(id, reason: reason);
      await load();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}