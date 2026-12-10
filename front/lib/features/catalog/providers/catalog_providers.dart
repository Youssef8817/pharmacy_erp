import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:state_notifier/state_notifier.dart';
import '../../../core/providers.dart';
import '../data/models/drug.dart';
import '../data/models/pharmacy.dart';
import '../data/models/availability.dart';
import '../data/repositories/drug_repository.dart';
import '../data/repositories/pharmacy_repository.dart';
import '../data/repositories/availability_repository.dart';

// ignore_for_file: extends_non_class, undefined_function, undefined_identifier, extra_positional_arguments

class DrugsState {
  final List<Drug> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  DrugsState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  DrugsState copyWith({
    List<Drug>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return DrugsState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class PharmaciesState {
  final List<Pharmacy> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  PharmaciesState({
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
}

class AvailabilityState {
  final List<AvailabilityItem> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  AvailabilityState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  AvailabilityState copyWith({
    List<AvailabilityItem>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return AvailabilityState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class AvailabilityItem {
  final int pharmacyId;
  final int drugId;
  final String status;
  final double price;
  final String updatedAt;

  AvailabilityItem({
    required this.pharmacyId,
    required this.drugId,
    required this.status,
    required this.price,
    required this.updatedAt,
  });

  factory AvailabilityItem.fromJson(Map<String, dynamic> json) {
    return AvailabilityItem(
      pharmacyId: json['pharmacyId'] as int,
      drugId: json['drugId'] as int,
      status: json['status'] as String,
      price: (json['price'] as num).toDouble(),
      updatedAt: json['updatedAt'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pharmacyId': pharmacyId,
      'drugId': drugId,
      'status': status,
      'price': price,
      'updatedAt': updatedAt,
    };
  }
}

class DrugsNotifier extends StateNotifier<DrugsState> {
  final DrugRepository _repository;

  DrugsNotifier(this._repository) : super(DrugsState());

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.hasMore && !state.isLoading) {
      await load();
    }
  }
}

class PharmaciesNotifier extends StateNotifier<PharmaciesState> {
  final PharmacyRepository _repository;

  PharmaciesNotifier(this._repository) : super(PharmaciesState());

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

class AvailabilityNotifier extends StateNotifier<AvailabilityState> {
  final AvailabilityRepository _repository;

  AvailabilityNotifier(this._repository) : super(AvailabilityState());

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.changes(cursor: refresh ? null : state.nextCursor);
      final items = response.items.map((e) => AvailabilityItem.fromJson(e.toJson())).toList();
      state = state.copyWith(
        items: refresh ? items : [...state.items, ...items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final drugsProvider = StateNotifierProvider<DrugsNotifier, DrugsState>((ref) {
  return DrugsNotifier(ref.watch(drugRepositoryProvider));
});

final pharmaciesProvider = StateNotifierProvider<PharmaciesNotifier, PharmaciesState>((ref) {
  return PharmaciesNotifier(ref.watch(pharmacyRepositoryProvider));
});

final availabilityProvider = StateNotifierProvider<AvailabilityNotifier, AvailabilityState>((ref) {
  return AvailabilityNotifier(ref.watch(availabilityRepositoryProvider));
});