import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';

/// Selected pharmacy for the Owner workspace. Persisted in secure
/// storage; ApiClient attaches it as X-Pharmacy-Id on every request.
class ActivePharmacyState extends Equatable {
  final List<AccessiblePharmacy> pharmacies;
  final int? activeId;

  const ActivePharmacyState({this.pharmacies = const [], this.activeId});

  AccessiblePharmacy? get active {
    for (final p in pharmacies) {
      if (p.id == activeId) return p;
    }
    return pharmacies.isEmpty ? null : pharmacies.first;
  }

  @override
  List<Object?> get props => [pharmacies, activeId];
}

class ActivePharmacyCubit extends Cubit<ActivePharmacyState> {
  final TokenStorage _storage;

  ActivePharmacyCubit(this._storage) : super(const ActivePharmacyState());

  Future<void> initFromUser(User user) async {
    var list = user.accessiblePharmacies;
    if (list.isEmpty && user.pharmacyId != null) {
      list = [
        AccessiblePharmacy(
          id: user.pharmacyId!,
          name: user.pharmacyName ?? 'صيدلتي',
        ),
      ];
    }
    final stored = await _storage.readActivePharmacyId();
    int? active;
    if (stored != null && list.any((p) => p.id == stored)) {
      active = stored;
    } else if (user.activePharmacyId != null &&
        list.any((p) => p.id == user.activePharmacyId)) {
      active = user.activePharmacyId;
    } else {
      active = list.isEmpty ? null : list.first.id;
    }
    if (active != null) await _storage.writeActivePharmacyId(active);
    if (!isClosed) {
      emit(ActivePharmacyState(pharmacies: list, activeId: active));
    }
  }

  Future<void> setActive(int id) async {
    await _storage.writeActivePharmacyId(id);
    if (!isClosed) {
      emit(ActivePharmacyState(pharmacies: state.pharmacies, activeId: id));
    }
  }
}

/// Section data holder for the SaaS v2 screens. Each section is loaded
/// independently; [sections] maps a key to the decoded payload.
class SaasOpsState extends Equatable {
  final Map<String, dynamic> sections;
  final String? loadingKey;
  final String? errorKey;
  final String? errorMessage;

  const SaasOpsState({
    this.sections = const {},
    this.loadingKey,
    this.errorKey,
    this.errorMessage,
  });

  dynamic section(String key) => sections[key];

  bool isLoading(String key) => loadingKey == key;

  @override
  List<Object?> get props => [sections, loadingKey, errorKey, errorMessage];
}

class SaasOpsCubit extends Cubit<SaasOpsState> {
  final SaasRepository _repo;

  SaasOpsCubit(this._repo) : super(const SaasOpsState());

  Future<void> _load(String key, Future<dynamic> Function() fetch) async {
    if (!isClosed) emit(_copy(loadingKey: key, clearError: true));
    try {
      final value = await fetch();
      if (isClosed) return;
      emit(_copy(sections: {...state.sections, key: value}, loadingKey: null));
    } catch (e) {
      if (isClosed) return;
      emit(
        _copy(loadingKey: null, errorKey: key, errorMessage: userMessageOf(e)),
      );
    }
  }

  SaasOpsState _copy({
    Map<String, dynamic>? sections,
    String? loadingKey,
    String? errorKey,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SaasOpsState(
      sections: sections ?? state.sections,
      loadingKey: loadingKey,
      errorKey: clearError ? null : (errorKey ?? state.errorKey),
      errorMessage: clearError ? null : (errorMessage ?? state.errorMessage),
    );
  }

  // Loads
  Future<void> loadDashboard(String period, {String? from, String? to}) =>
      _load('dashboard', () => _repo.dashboard(period, from: from, to: to));
  Future<void> loadOwnerWorkspace(String period) =>
      _load('owner', () => _repo.ownerWorkspace(period));
  Future<void> loadPharmacies() =>
      _load('pharmacies', () => _repo.pharmacies());
  Future<void> loadPharmacyDetail(int id) =>
      _load('pharmacy:$id', () => _repo.pharmacyDetail(id));
  Future<void> loadUsers() => _load('users', () => _repo.users());
  // Shift/cashbox methods moved to ShiftCubit
  Future<void> loadFinancials(String period) =>
      _load('financials', () => _repo.financialSummary(period));
  Future<void> loadCashStatement(String period, String? type) =>
      _load('cashStatement', () => _repo.cashStatement(period, type));
  Future<void> loadExpenses() => _load('expenses', () => _repo.expenses());
  Future<void> loadSuppliers() => _load('suppliers', () => _repo.suppliers());
  Future<void> loadSupplierStatement(int id) =>
      _load('supplierStatement', () => _repo.supplierStatement(id));
  Future<void> loadPurchases() => _load('purchases', () => _repo.purchases());
  Future<void> loadPurchaseDetail(int id) =>
      _load('purchase:$id', () => _repo.purchaseDetail(id));
  Future<void> loadProducts({
    String? q,
    String? category,
    bool? isLocal,
    bool central = false,
  }) => _load(
    central ? 'centralCatalog' : 'products',
    () => _repo.products(
      q: q,
      category: category,
      isLocal: isLocal,
      central: central,
    ),
  );
  Future<void> loadDrugDetail(int id) =>
      _load('drug:$id', () => _repo.drugDetail(id));
  Future<void> loadStockOverview() =>
      _load('stockOverview', () => _repo.stockOverview());
  Future<void> loadStockBatches() =>
      _load('stockBatches', () => _repo.stockBatches());
  Future<void> loadStockMovements() =>
      _load('stockMovements', () => _repo.stockMovements());
  Future<void> loadSales(String period, {String? q}) =>
      _load('sales', () => _repo.sales(period, q: q));
  Future<void> loadCustomerReturns() =>
      _load('customerReturns', () => _repo.customerReturns());
  Future<void> loadSupplierReturns() =>
      _load('supplierReturns', () => _repo.supplierReturns());
  Future<void> loadStocktakes() =>
      _load('stocktakes', () => _repo.stocktakes());
  Future<void> loadStocktakeDetail(int id) =>
      _load('stocktake:$id', () => _repo.stocktakeDetail(id));
  Future<void> loadReport(
    String kind, {
    String period = '30d',
    int? days,
    String? status,
  }) => _load(
    'report:$kind',
    () => _repo.report(kind, period: period, days: days, status: status),
  );
  Future<void> loadSettings() => _load('settings', () => _repo.settings());
  Future<void> loadActivityLogs() =>
      _load('activityLogs', () => _repo.activityLogs());

  // Actions (errors propagate to the calling screen for snackbars).
  Future<Map<String, dynamic>> createPharmacy(Map<String, dynamic> d) async {
    final r = await _repo.createPharmacy(d);
    await loadPharmacies();
    return r;
  }

  Future<Map<String, dynamic>> updatePharmacy(
    int id,
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.updatePharmacy(id, d);
    await loadPharmacies();
    return r;
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> d) async {
    final r = await _repo.createUser(d);
    await loadUsers();
    return r;
  }

  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.updateUser(id, d);
    await loadUsers();
    return r;
  }

  Future<void> suspendUser(int id) async {
    await _repo.suspendUser(id);
    await loadUsers();
  }

  // Shift/cashbox actions moved to ShiftCubit
  Future<Map<String, dynamic>> createExpense(Map<String, dynamic> d) async {
    final r = await _repo.createExpense(d);
    await loadExpenses();
    return r;
  }

  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> d) async {
    final r = await _repo.createSupplier(d);
    await loadSuppliers();
    return r;
  }

  Future<Map<String, dynamic>> createSupplierPayment(
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.createSupplierPayment(d);
    await loadSuppliers();
    return r;
  }

  Future<Map<String, dynamic>> createPurchase(Map<String, dynamic> d) async {
    final r = await _repo.createPurchase(d);
    await loadPurchases();
    return r;
  }

  Future<Map<String, dynamic>> createDrug(Map<String, dynamic> d) async {
    final r = await _repo.createDrug(d);
    await loadProducts(isLocal: true);
    return r;
  }

  Future<Map<String, dynamic>> updateDrug(
    int id,
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.updateDrug(id, d);
    await loadProducts();
    return r;
  }

  Future<void> deleteDrug(int id) async {
    await _repo.deleteDrug(id);
    await loadProducts();
  }

  Future<Map<String, dynamic>> receiveStock(Map<String, dynamic> d) async {
    final r = await _repo.receiveStock(d);
    await Future.wait([
      loadStockOverview(),
      loadStockBatches(),
      loadStockMovements(),
    ]);
    return r;
  }

  Future<void> adjustStock(Map<String, dynamic> d) async {
    await _repo.adjustStock(d);
    await Future.wait([
      loadStockOverview(),
      loadStockBatches(),
      loadStockMovements(),
    ]);
  }

  Future<Map<String, dynamic>> createCustomerReturn(
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.createCustomerReturn(d);
    await loadCustomerReturns();
    return r;
  }

  Future<Map<String, dynamic>> createSupplierReturn(
    Map<String, dynamic> d,
  ) async {
    final r = await _repo.createSupplierReturn(d);
    await loadSupplierReturns();
    return r;
  }

  Future<Map<String, dynamic>> createStocktake(Map<String, dynamic> d) async {
    final r = await _repo.createStocktake(d);
    await loadStocktakes();
    return r;
  }

  Future<Map<String, dynamic>> recordStocktake(
    int id,
    List<Map<String, dynamic>> items,
  ) async {
    final r = await _repo.recordStocktake(id, items);
    await loadStocktakeDetail(id);
    return r;
  }

  Future<Map<String, dynamic>> approveStocktake(int id) async {
    final r = await _repo.approveStocktake(id);
    await Future.wait([
      loadStocktakeDetail(id),
      loadStocktakes(),
      loadStockOverview(),
      loadStockBatches(),
    ]);
    return r;
  }

  Future<Map<String, dynamic>> cancelStocktake(int id) async {
    final r = await _repo.cancelStocktake(id);
    await loadStocktakes();
    return r;
  }

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> d) async {
    final r = await _repo.updateSettings(d);
    await loadSettings();
    return r;
  }
}
