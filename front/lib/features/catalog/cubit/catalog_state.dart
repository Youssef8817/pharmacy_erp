import 'package:equatable/equatable.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/catalog/data/models/availability.dart';

abstract class DrugsState extends Equatable {
  const DrugsState();

  @override
  List<Object?> get props => [];
}

class DrugsInitial extends DrugsState {}

class DrugsLoading extends DrugsState {}

class DrugsLoaded extends DrugsState {
  final List<Drug> items;
  final String? nextCursor;
  final bool hasMore;

  const DrugsLoaded({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [items, nextCursor, hasMore];
}

class DrugsError extends DrugsState {
  final String message;

  const DrugsError(this.message);

  @override
  List<Object?> get props => [message];
}

class PharmaciesState extends Equatable {
  final List<Pharmacy> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  const PharmaciesState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  PharmaciesState copyWith({
    List<Pharmacy>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return PharmaciesState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, nextCursor, hasMore, isLoading, error];
}

class PharmaciesInitial extends PharmaciesState {}

class BranchesState extends Equatable {
  final List<Branch> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  const BranchesState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  BranchesState copyWith({
    List<Branch>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return BranchesState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, nextCursor, hasMore, isLoading, error];
}

class BranchesInitial extends BranchesState {}

class AvailabilityCubitState extends Equatable {
  final List<AvailabilityState> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  const AvailabilityCubitState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  AvailabilityCubitState copyWith({
    List<AvailabilityState>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return AvailabilityCubitState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, nextCursor, hasMore, isLoading, error];
}

class AvailabilityCubitInitial extends AvailabilityCubitState {}