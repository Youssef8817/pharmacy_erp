import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';

/// Shift and cashbox state for the POS and Cashbox screens.
/// Decoupled from SaasOpsCubit so shift state is available without
/// the entire SaaS workspace payload.
class ShiftState extends Equatable {
  final Map<String, dynamic>? cashbox;
  final Map<String, dynamic>? currentShift;
  final List<Map<String, dynamic>> shifts;
  final String? loadingKey;
  final String? errorKey;
  final String? errorMessage;

  const ShiftState({
    this.cashbox,
    this.currentShift,
    this.shifts = const [],
    this.loadingKey,
    this.errorKey,
    this.errorMessage,
  });

  bool isLoading(String key) => loadingKey == key;

  dynamic section(String key) {
    switch (key) {
      case 'cashbox':
        return cashbox;
      case 'currentShift':
        return currentShift;
      case 'shifts':
        return shifts;
      default:
        return null;
    }
  }

  @override
  List<Object?> get props => [
        cashbox,
        currentShift,
        shifts,
        loadingKey,
        errorKey,
        errorMessage,
      ];

  static const _unset = Object();

  /// `cashbox` / `currentShift` keep their value when omitted; pass `null`
  /// explicitly to clear them (e.g. no open shift).
  ShiftState copyWith({
    Object? cashbox = _unset,
    Object? currentShift = _unset,
    List<Map<String, dynamic>>? shifts,
    String? loadingKey,
    String? errorKey,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShiftState(
      cashbox: identical(cashbox, _unset)
          ? this.cashbox
          : cashbox as Map<String, dynamic>?,
      currentShift: identical(currentShift, _unset)
          ? this.currentShift
          : currentShift as Map<String, dynamic>?,
      shifts: shifts ?? this.shifts,
      loadingKey: loadingKey,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Cubit managing the cashbox and shift lifecycle.
/// Owned by the shell so the POS can read shift status without
/// the full SaasOpsCubit payload.
class ShiftCubit extends Cubit<ShiftState> {
  final SaasRepository _repo;

  ShiftCubit(this._repo) : super(const ShiftState());

  Future<void> _load(String key, Future<dynamic> Function() fetch) async {
    if (!isClosed) emit(state.copyWith(loadingKey: key, clearError: true));
    try {
      final value = await fetch();
      if (isClosed) return;
      final update = <String, dynamic>{key: value};
      if (key == 'cashbox') {
        emit(state.copyWith(cashbox: update[key] as Map<String, dynamic>?, loadingKey: null, clearError: true));
      } else if (key == 'currentShift') {
        emit(state.copyWith(currentShift: update[key] as Map<String, dynamic>?, loadingKey: null, clearError: true));
      } else if (key == 'shifts') {
        emit(state.copyWith(shifts: update[key] as List<Map<String, dynamic>>, loadingKey: null, clearError: true));
      }
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        loadingKey: null,
        errorKey: key,
        errorMessage: userMessageOf(e),
      ));
    }
  }

  // Loads
  Future<void> loadCashbox() => _load('cashbox', () => _repo.cashbox());
  Future<void> loadCurrentShift() => _load('currentShift', () => _repo.currentShift());
  Future<void> loadShifts() => _load('shifts', () => _repo.shifts());

  // Actions
  Future<Map<String, dynamic>> openShift(double opening, String? notes) async {
    final r = await _repo.openShift(opening, notes);
    await Future.wait([loadCashbox(), loadCurrentShift(), loadShifts()]);
    return r;
  }

  Future<Map<String, dynamic>> closeShift(
    int id,
    double actual,
    String? notes,
  ) async {
    final r = await _repo.closeShift(id, actual, notes);
    await Future.wait([loadCashbox(), loadCurrentShift(), loadShifts()]);
    return r;
  }

  Future<void> manualMovement(String type, double amount, String? notes) async {
    await _repo.manualMovement(type, amount, notes);
    await Future.wait([loadCashbox(), loadCurrentShift()]);
  }
}
