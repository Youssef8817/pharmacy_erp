import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'core/di/service_locator.dart';
import 'core/cubits.dart';
import 'features/sync/delta_sync.dart';
import 'features/sync/data/models/sync_state_hive.dart';
import 'features/sync/data/offline_queue_service.dart';
import 'features/pos/pos_screen.dart';
import 'features/inventory/inventory_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/pharma_finder/reservations_screen.dart';
import 'features/pharma_finder/sync_status_screen.dart';
import 'features/pharma_finder/search_insights_screen.dart';
import 'features/pharma_finder/branch_selector.dart';

final FocusNode _posSearchFocusNode = FocusNode();

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class _PayIntent extends Intent {
  const _PayIntent();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await init();

  runApp(const PharmacyApp());
}

class PharmacyApp extends StatelessWidget {
  const PharmacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()..checkAuth()),
        BlocProvider<SalesCubit>(create: (_) => sl<SalesCubit>()),
        BlocProvider<CartCubit>(create: (_) => CartCubit()),
        BlocProvider<ReservationsCubit>(create: (_) => sl<ReservationsCubit>()),
        BlocProvider<PurchasesCubit>(create: (_) => sl<PurchasesCubit>()),
        BlocProvider<StockBatchesCubit>(create: (_) => sl<StockBatchesCubit>()),
        BlocProvider<StockAdjustmentsCubit>(create: (_) => sl<StockAdjustmentsCubit>()),
        BlocProvider<ReportsCubit>(create: (_) => sl<ReportsCubit>()),
        BlocProvider<DrugsCubit>(create: (_) => sl<DrugsCubit>()),
        BlocProvider<PharmaciesCubit>(create: (_) => sl<PharmaciesCubit>()),
        BlocProvider<BranchesCubit>(create: (_) => sl<BranchesCubit>()),
        BlocProvider<AvailabilityCubit>(create: (_) => sl<AvailabilityCubit>()),
        BlocProvider<PharmaFinderCubit>(create: (_) => sl<PharmaFinderCubit>()),
      ],
      child: Shortcuts(
        shortcuts: {
          LogicalKeySet(LogicalKeyboardKey.f2): const _FocusSearchIntent(),
          LogicalKeySet(LogicalKeyboardKey.f9): const _PayIntent(),
        },
        child: Actions(
          actions: {
            _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
              onInvoke: (_) {
                final node = FocusScope.of(context);
                node.requestFocus(_posSearchFocusNode);
                return null;
              },
            ),
            _PayIntent: CallbackAction<_PayIntent>(
              onInvoke: (_) {
                context.go('/pos/pay');
                return null;
              },
            ),
          },
          child: MaterialApp.router(
            title: 'نظام إدارة الصيدلية',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: const Color(0xFF0D9488),
            ),
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final authState = context.read<AuthCubit>().state;
    final isLoggedIn = authState is AuthAuthenticated;
    final isLoginRoute = state.matchedLocation == '/login';

    if (!isLoggedIn && !isLoginRoute) {
      return '/login';
    }
    if (isLoggedIn && isLoginRoute) {
      return '/';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, _) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (_, _) => const ResponsiveHomeShell(),
    ),
    GoRoute(
      path: '/branches',
      builder: (_, _) => const BranchSelectorScreen(),
    ),
    GoRoute(
      path: '/sync-status/:branchId',
      builder: (_, state) => SyncStatusScreen(branchId: int.parse(state.pathParameters['branchId']!)),
    ),
    GoRoute(
      path: '/reservations',
      builder: (_, _) => const ReservationsScreen(),
    ),
    GoRoute(
      path: '/search-insights',
      builder: (_, _) => const SearchInsightsScreen(),
    ),
    GoRoute(
      path: '/pos/pay',
      builder: (_, _) => const PayScreen(),
    ),
  ],
);

class ResponsiveHomeShell extends StatefulWidget {
  const ResponsiveHomeShell({super.key});

  @override
  State<ResponsiveHomeShell> createState() => _ResponsiveHomeShellState();
}

class _ResponsiveHomeShellState extends State<ResponsiveHomeShell> {
  int _idx = 0;
  final _pages = const [PosScreen(), InventoryScreen(), ReportsScreen(), ReservationsScreen(), SearchInsightsScreen()];

  @override
  void dispose() {
    _posSearchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    if (isMobile) {
      return Scaffold(
        body: IndexedStack(
          index: _idx,
          children: _pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: (i) => setState(() => _idx = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale),
              label: 'نقطة البيع',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'المخزون',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'التقارير',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outlined),
              selectedIcon: Icon(Icons.bookmark),
              label: 'الحجوزات',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'الرؤى',
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _idx,
            labelType: NavigationRailLabelType.all,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.point_of_sale_outlined),
                selectedIcon: Icon(Icons.point_of_sale),
                label: Text('نقطة البيع'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: Text('المخزون'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: Text('التقارير'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.bookmark_outlined),
                selectedIcon: Icon(Icons.bookmark),
                label: Text('الحجوزات'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: Text('الرؤى'),
              ),
            ],
            onDestinationSelected: (i) => setState(() => _idx = i),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _pages[_idx]),
        ],
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Theme.of(context).colorScheme.error),
          );
        }
      },
      child: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_pharmacy, size: 64, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 24),
                      Text('نظام إدارة الصيدلية', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      Text('تسجيل الدخول', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (v) => (v?.isEmpty ?? true) ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock),
                        ),
                        obscureText: true,
                        validator: (v) => (v?.isEmpty ?? true) ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 24),
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          return Column(
                            children: [
                              if (state is AuthError)
                                Text(
                                  state.message,
                                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                                  textAlign: TextAlign.center,
                                ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: FilledButton(
                                  onPressed: state is AuthLoading
                                      ? null
                                      : () async {
                                          if (_formKey.currentState!.validate()) {
                                            await context.read<AuthCubit>().login(
                                              _emailController.text,
                                              _passwordController.text,
                                            );
                                          }
                                        },
                                  child: state is AuthLoading
                                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Text('تسجيل الدخول'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PayScreen extends StatelessWidget {
  const PayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدفع')),
      body: const Center(child: Text('شاشة الدفع - قيد التطوير')),
    );
  }
}