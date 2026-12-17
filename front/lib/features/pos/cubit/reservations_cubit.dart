import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/pos/data/repositories/reservation_repository.dart';

import 'pos_state.dart';

/// Single-reservation lookup/accept/reject (backend has no list endpoint).
class ReservationsCubit extends Cubit<ReservationsState> {
  final ReservationRepository _repository;

  ReservationsCubit(this._repository) : super(const ReservationsState());

  int _generation = 0;

  Future<void> lookup(int id) async {
    final generation = ++_generation;
    if (!isClosed) {
      emit(const ReservationsState(status: ReservationLookupStatus.loading));
    }
    try {
      final reservation = await _repository.getById(id);
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.loaded,
          reservation: reservation,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.error,
          error: userMessageOf(e),
        ),
      );
    }
  }

  Future<void> accept(int id) async {
    final generation = ++_generation;
    try {
      final reservation = await _repository.accept(id);
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.loaded,
          reservation: reservation,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.error,
          reservation: state.reservation,
          error: userMessageOf(e),
        ),
      );
    }
  }

  Future<void> reject(int id) async {
    final generation = ++_generation;
    try {
      final reservation = await _repository.reject(id);
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.loaded,
          reservation: reservation,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(
        ReservationsState(
          status: ReservationLookupStatus.error,
          reservation: state.reservation,
          error: userMessageOf(e),
        ),
      );
    }
  }

  void clear() {
    if (!isClosed) emit(const ReservationsState());
  }
}
