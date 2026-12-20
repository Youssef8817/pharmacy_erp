import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/app.dart';
import 'package:front/core/api_client_interface.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/features/auth/data/repositories/auth_repository.dart';
import 'package:front/features/auth/presentation/login_screen.dart';
import 'package:front/features/catalog/cubit/availability_cubit.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/cubit/pharmacies_cubit.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/repositories/pharma_finder_repository.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/inventory/cubit/purchases_cubit.dart';
import 'package:front/features/inventory/cubit/stock_adjustments_cubit.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/repositories/purchase_repository.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/inventory/data/repositories/stock_batch_repository.dart';
import 'package:front/features/pharma_finder/cubit/pharma_finder_cubit.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/reservations_cubit.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/data/repositories/reservation_repository.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/data/repositories/report_repository.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockTokenStorage extends Mock implements TokenStorage {}

class _StubApi implements ApiClientInterface {
  @override
  final Dio dio = Dio();
  @override
  final TokenStorage tokenStorage = MockTokenStorage();
  Future<Response<dynamic>> _empty(String path) async => Response<dynamic>(
    data: {},
    statusCode: 200,
    requestOptions: RequestOptions(path: path),
  );
  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async => _empty(path);
  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async => _empty(path);
  @override
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async => _empty(path);
  @override
  Future<Response<dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async => _empty(path);
  @override
  Future<void> setToken(String? token) async {}
  @override
  Future<void> clearSession() async {}
}

class _StubSaasOpsCubit extends SaasOpsCubit {
  _StubSaasOpsCubit() : super(SaasRepository(_StubApi()));
}

class FakeAuthCubit extends AuthCubit {
  FakeAuthCubit(AuthState state)
    : super(MockAuthRepository(), MockTokenStorage()) {
    emit(state);
  }
  @override
  Future<void> checkAuth() async {}
  @override
  Future<void> login(LoginRequest request) async {}
  @override
  Future<void> register(RegisterRequest request) async {}
  @override
  Future<void> logout() async {}
  @override
  void handleSessionExpired() {}
}

const testUser = User(
  id: 1,
  name: 'Owner',
  email: 'al-shifa-owner@pharmacy.test',
  role: 'owner',
  pharmacyId: 1,
);

Widget _app(AuthCubit cubit) => MaterialApp.router(
  routerConfig: createAppRouter(cubit),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('ar'), Locale('en')],
);

List<BlocProvider> _shellProviders(AuthCubit authCubit) {
  final api = _StubApi();
  final queue = OfflineQueueService(Connectivity());
  return [
    BlocProvider<AuthCubit>.value(value: authCubit),
    BlocProvider<ActivePharmacyCubit>.value(
      value: ActivePharmacyCubit(MockTokenStorage()),
    ),
    BlocProvider<SaasOpsCubit>.value(value: _StubSaasOpsCubit()),
    BlocProvider<ShiftCubit>.value(value: ShiftCubit(SaasRepository(api))),
    BlocProvider<DrugsCubit>.value(value: DrugsCubit(DrugRepository(api))),
    BlocProvider<PharmaciesCubit>.value(
      value: PharmaciesCubit(PharmacyRepository(api)),
    ),
    BlocProvider<AvailabilityCubit>.value(
      value: AvailabilityCubit(AvailabilityRepository(api)),
    ),
    BlocProvider<PharmaFinderCubit>.value(
      value: PharmaFinderCubit(PharmaFinderRepository(api)),
    ),
    BlocProvider<CartCubit>.value(value: CartCubit()),
    BlocProvider<SalesCubit>.value(
      value: SalesCubit(SaleRepository(api), queue),
    ),
    BlocProvider<ReservationsCubit>.value(
      value: ReservationsCubit(ReservationRepository(api)),
    ),
    BlocProvider<PurchasesCubit>.value(
      value: PurchasesCubit(PurchaseRepository(api)),
    ),
    BlocProvider<StockBatchesCubit>.value(
      value: StockBatchesCubit(StockBatchRepository(api)),
    ),
    BlocProvider<StockAdjustmentsCubit>.value(
      value: StockAdjustmentsCubit(StockAdjustmentRepository(api), queue),
    ),
    BlocProvider<ReportsCubit>.value(
      value: ReportsCubit(ReportRepository(api)),
    ),
  ];
}

void main() {
  testWidgets('auth redirect round trip', (tester) async {
    tester.view.physicalSize = const Size(1800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Unauthenticated: lands on /login; / is guarded back to /login.
    final unauth = FakeAuthCubit(const AuthUnauthenticated());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: _shellProviders(unauth),
        child: _app(unauth),
      ),
    );
    final router = GoRouter.of(tester.firstElement(find.byType(LoginScreen)));
    expect(router.state.matchedLocation, '/login');

    router.go('/');
    await tester.pump();
    router.refresh();
    await tester.pump();
    expect(router.state.matchedLocation, '/login');

    // Authenticated: redirected from /login to the dashboard (/).
    // Before the fix this stayed at /login (redirect returned null).
    final auth = FakeAuthCubit(const AuthAuthenticated(testUser));
    await tester.pumpWidget(
      MultiBlocProvider(providers: _shellProviders(auth), child: _app(auth)),
    );
    final router2 = GoRouter.of(tester.element(find.byType(HomeShell)));

    expect(router2.state.matchedLocation, '/');

    // No redirect loop on refresh.
    router2.refresh();
    await tester.pump();
    expect(router2.state.matchedLocation, '/');

    router2.go('/inventory');
    await tester.pump();
    expect(router2.state.matchedLocation, '/inventory');
    expect(tester.widget<HomeShell>(find.byType(HomeShell)).initialIndex, 2);

    router2.go('/pos');
    await tester.pump();
    expect(router2.state.matchedLocation, '/pos');
    expect(tester.widget<HomeShell>(find.byType(HomeShell)).initialIndex, 1);

    router2.go('/reports');
    await tester.pump();
    expect(router2.state.matchedLocation, '/reports');
    expect(tester.widget<HomeShell>(find.byType(HomeShell)).initialIndex, 4);
  });
}
