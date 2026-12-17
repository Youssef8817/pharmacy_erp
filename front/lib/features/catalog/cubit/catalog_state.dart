import 'package:equatable/equatable.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';

/// Sentinel for nullable copyWith fields: distinguishes "keep current"
/// from "set to null" (errors and cursors must be clearable).
const Object unset = Object();

enum ListStatus { initial, loading, loaded, error }

class DrugsState extends Equatable {
  final ListStatus status;
  final List<Drug> items;
  final String? nextCursor;
  final bool hasMore;
  final String? error;

  const DrugsState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.error,
  });

  DrugsState copyWith({
    ListStatus? status,
    List<Drug>? items,
    Object? nextCursor = unset,
    bool? hasMore,
    Object? error = unset,
  }) {
    return DrugsState(
      status: status ?? this.status,
      items: items ?? this.items,
      nextCursor: identical(nextCursor, unset)
          ? this.nextCursor
          : nextCursor as String?,
      hasMore: hasMore ?? this.hasMore,
      error: identical(error, unset) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props => [status, items, nextCursor, hasMore, error];
}

class PharmaciesState extends Equatable {
  final ListStatus status;
  final List<Pharmacy> items;
  final String? nextCursor;
  final bool hasMore;
  final String? error;

  const PharmaciesState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.error,
  });

  PharmaciesState copyWith({
    ListStatus? status,
    List<Pharmacy>? items,
    Object? nextCursor = unset,
    bool? hasMore,
    Object? error = unset,
  }) {
    return PharmaciesState(
      status: status ?? this.status,
      items: items ?? this.items,
      nextCursor: identical(nextCursor, unset)
          ? this.nextCursor
          : nextCursor as String?,
      hasMore: hasMore ?? this.hasMore,
      error: identical(error, unset) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props => [status, items, nextCursor, hasMore, error];
}

class BranchesState extends Equatable {
  final ListStatus status;
  final List<Branch> items;
  final SyncStatus? syncStatus;
  final String? error;

  const BranchesState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.syncStatus,
    this.error,
  });

  BranchesState copyWith({
    ListStatus? status,
    List<Branch>? items,
    Object? syncStatus = unset,
    Object? error = unset,
  }) {
    return BranchesState(
      status: status ?? this.status,
      items: items ?? this.items,
      syncStatus: identical(syncStatus, unset)
          ? this.syncStatus
          : syncStatus as SyncStatus?,
      error: identical(error, unset) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props => [status, items, syncStatus, error];
}

class AvailabilityListState extends Equatable {
  final ListStatus status;
  final List<AvailabilityState> items;
  final String? nextCursor;
  final bool hasMore;
  final String? error;

  const AvailabilityListState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.error,
  });

  AvailabilityListState copyWith({
    ListStatus? status,
    List<AvailabilityState>? items,
    Object? nextCursor = unset,
    bool? hasMore,
    Object? error = unset,
  }) {
    return AvailabilityListState(
      status: status ?? this.status,
      items: items ?? this.items,
      nextCursor: identical(nextCursor, unset)
          ? this.nextCursor
          : nextCursor as String?,
      hasMore: hasMore ?? this.hasMore,
      error: identical(error, unset) ? this.error : error as String?,
    );
  }

  @override
  List<Object?> get props => [status, items, nextCursor, hasMore, error];
}
