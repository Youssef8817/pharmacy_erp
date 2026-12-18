import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/app_theme.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/pharma_logo.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/auth/presentation/login_screen.dart';
import 'package:front/features/catalog/cubit/availability_cubit.dart';
import 'package:front/features/catalog/cubit/branches_cubit.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/cubit/pharmacies_cubit.dart';
import 'package:front/features/inventory/cubit/purchases_cubit.dart';
import 'package:front/features/inventory/cubit/stock_adjustments_cubit.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/inventory_screen.dart';
import 'package:front/features/pharma_finder/branch_selector.dart';
import 'package:front/features/pharma_finder/cubit/pharma_finder_cubit.dart';
import 'package:front/features/pharma_finder/reservations_screen.dart';
import 'package:front/features/pharma_finder/search_insights_screen.dart';
import 'package:front/features/pharma_finder/sync_status_screen.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/reservations_cubit.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/pos_screen.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/reports_screen.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/features/saas_ops/presentation/dashboard_screen.dart';
import 'package:front/features/saas_ops/presentation/users_settings_screen.dart';
import 'package:front/features/sync/delta_sync.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// App-level locale state, toggled from the shell trailing action.
class AppLocaleScope extends InheritedNotifier<ValueNotifier<Locale>> {
  const AppLocaleScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ValueNotifier<Locale> of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocaleScope>()!;
    return scope.notifier!;
  }

  static void toggle(BuildContext context) {
    final notifier = of(context);
    notifier.value = notifier.value.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
  }
}

/// Bridges [AuthCubit] state changes to GoRouter's refresh mechanism.
class _AuthRefreshListenable extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  _AuthRefreshListenable(AuthCubit authCubit) {
    _subscription = authCubit.stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

bool _isOwner(AuthState state) =>
    state is AuthAuthenticated && state.user.role == 'owner';

bool _isProtectedRoute(String location) {
  final protectedRoutes = ['/users', '/settings', '/pharmacies'];
  return protectedRoutes.any((r) => location.startsWith(r));
}

GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthRefreshListenable(authCubit),
    redirect: (context, state) {
      final authState = authCubit.state;
      final isLoginRoute = state.matchedLocation == '/login';
      final isAuthenticated = authState is AuthAuthenticated;
      final isResolving = authState is AuthInitial || authState is AuthLoading;

      if (isResolving) return null;
      if (!isAuthenticated && !isLoginRoute) return '/login';
      if (isAuthenticated && isLoginRoute) return '/';

      if (isAuthenticated &&
          _isProtectedRoute(state.matchedLocation) &&
          !_isOwner(authState)) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, _) => const HomeShell()),
      GoRoute(
        path: '/branches',
        builder: (_, _) => const BranchSelectorScreen(),
      ),
      GoRoute(
        path: '/sync-status/:branchId',
        redirect: (context, state) {
          final id = int.tryParse(state.pathParameters['branchId'] ?? '');
          return id == null ? '/branches' : null;
        },
        builder: (_, state) => SyncStatusScreen(
          branchId: int.tryParse(state.pathParameters['branchId'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/reservations',
        builder: (_, _) => const ReservationsScreen(),
      ),
      GoRoute(
        path: '/search-insights',
        builder: (_, _) => const SearchInsightsScreen(),
      ),
    ],
  );
}

class PharmacyApp extends StatefulWidget {
  const PharmacyApp({super.key});

  @override
  State<PharmacyApp> createState() => _PharmacyAppState();
}

class _PharmacyAppState extends State<PharmacyApp> {
  final ValueNotifier<Locale> _localeNotifier = ValueNotifier<Locale>(
    const Locale('ar'),
  );
  final ValueNotifier<ThemeMode> _themeNotifier = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );
  late final GoRouter _router;
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    final authCubit = sl<AuthCubit>();
    _router = createAppRouter(authCubit);
    _authSubscription = authCubit.stream.listen((state) {
      final sync = sl<DeltaSync>();
      if (state is AuthAuthenticated && _authCheckCompleted) {
        sync.start();
      } else if (state is AuthUnauthenticated) {
        sync.stop();
      }
    });
    _connectivitySubscription = sl<Connectivity>().onConnectivityChanged.listen(
      (results) {
        if (!results.contains(ConnectivityResult.none)) {
          unawaited(sl<DeltaSync>().syncNow());
        }
      },
    );
    unawaited(_initAuth(authCubit));
  }

  bool _authCheckCompleted = false;

  Future<void> _initAuth(AuthCubit authCubit) async {
    await authCubit.checkAuth();
    if (!mounted) return;
    _authCheckCompleted = true;
    // If checkAuth completed with AuthAuthenticated, start sync now.
    if (authCubit.state is AuthAuthenticated) {
      sl<DeltaSync>().start();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _connectivitySubscription?.cancel();
    sl<DeltaSync>().stop();
    _router.dispose();
    _localeNotifier.dispose();
    _themeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = sl<AuthCubit>();
    return AppThemeScope(
      notifier: _themeNotifier,
      child: AppLocaleScope(
        notifier: _localeNotifier,
        child: MultiBlocProvider(
          providers: [
            // Application-lifetime cubits: value ownership, never closed
            // by the widget tree.
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<ActivePharmacyCubit>.value(
              value: sl<ActivePharmacyCubit>(),
            ),
            BlocProvider<SaasOpsCubit>(create: (_) => sl<SaasOpsCubit>()),
            BlocProvider<ShiftCubit>(create: (_) => sl<ShiftCubit>()),
            BlocProvider<SalesCubit>(create: (_) => sl<SalesCubit>()),
            BlocProvider<CartCubit>(create: (_) => sl<CartCubit>()),
            BlocProvider<ReservationsCubit>(
              create: (_) => sl<ReservationsCubit>(),
            ),
            BlocProvider<PurchasesCubit>(create: (_) => sl<PurchasesCubit>()),
            BlocProvider<StockBatchesCubit>(
              create: (_) => sl<StockBatchesCubit>(),
            ),
            BlocProvider<StockAdjustmentsCubit>(
              create: (_) => sl<StockAdjustmentsCubit>(),
            ),
            BlocProvider<ReportsCubit>(create: (_) => sl<ReportsCubit>()),
            BlocProvider<DrugsCubit>(create: (_) => sl<DrugsCubit>()),
            BlocProvider<PharmaciesCubit>(create: (_) => sl<PharmaciesCubit>()),
            BlocProvider<BranchesCubit>(create: (_) => sl<BranchesCubit>()),
            BlocProvider<AvailabilityCubit>(
              create: (_) => sl<AvailabilityCubit>(),
            ),
            BlocProvider<PharmaFinderCubit>(
              create: (_) => sl<PharmaFinderCubit>(),
            ),
          ],
          child: ValueListenableBuilder<ThemeMode>(
            valueListenable: _themeNotifier,
            builder: (context, themeMode, _) {
              return ValueListenableBuilder<Locale>(
                valueListenable: _localeNotifier,
                builder: (context, locale, _) {
                  return MaterialApp.router(
                    title: 'PharmaPro ERP',
                    debugShowCheckedModeBanner: false,
                    locale: locale,
                    themeMode: themeMode,
                    supportedLocales: const [Locale('ar'), Locale('en')],
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    theme: AppTheme.light(),
                    darkTheme: AppTheme.dark(),
                    routerConfig: _router,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class _PayIntent extends Intent {
  const _PayIntent();
}

/// Responsive shell: NavigationRail on desktop, NavigationBar on mobile.
/// Both form factors use the same [IndexedStack] page host so tab state
/// (POS cart search, scroll positions) survives navigation identically.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  Future<void> Function()? _payAction;
  VoidCallback? _focusSearchAction;

  List<Widget> _buildPages(AuthState authState) {
    final isOwner =
        authState is AuthAuthenticated && authState.user.role == 'owner';
    final canManagePharmacies =
        authState is AuthAuthenticated &&
        authState.user.hasPermission('pharmacies');
    final canManageUsers =
        authState is AuthAuthenticated && authState.user.hasPermission('users');
    final canManageSettings =
        authState is AuthAuthenticated &&
        authState.user.hasPermission('settings');

    final pages = <Widget>[
      const DashboardScreen(),
      PosScreen(
        onPayActionReady: (action) => _payAction = action,
        onFocusSearchReady: (action) => _focusSearchAction = action,
      ),
      const InventoryScreen(),
      const ReservationsScreen(),
      const ReportsScreen(),
    ];

    if (canManageUsers || canManageSettings) {
      pages.add(const UsersSettingsScreen());
    }

    return pages;
  }

  List<NavigationDestination> _buildDestinations(
    AppLocalizations l10n,
    AuthState authState,
  ) {
    final isOwner =
        authState is AuthAuthenticated && authState.user.role == 'owner';
    final canManagePharmacies =
        authState is AuthAuthenticated &&
        authState.user.hasPermission('pharmacies');
    final canManageUsers =
        authState is AuthAuthenticated && authState.user.hasPermission('users');
    final canManageSettings =
        authState is AuthAuthenticated &&
        authState.user.hasPermission('settings');

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(
          LucideIcons.layoutDashboard,
          size: DesignTokens.iconMd,
        ),
        selectedIcon: const Icon(
          LucideIcons.layoutDashboard,
          size: DesignTokens.iconMd,
        ),
        label: l10n.navDashboard,
      ),
      NavigationDestination(
        icon: const Icon(LucideIcons.shoppingCart, size: DesignTokens.iconMd),
        selectedIcon: const Icon(
          LucideIcons.shoppingCart,
          size: DesignTokens.iconMd,
        ),
        label: l10n.navPos,
      ),
      NavigationDestination(
        icon: const Icon(LucideIcons.package, size: DesignTokens.iconMd),
        selectedIcon: const Icon(
          LucideIcons.package,
          size: DesignTokens.iconMd,
        ),
        label: l10n.navInventory,
      ),
      NavigationDestination(
        icon: const Icon(LucideIcons.calendarCheck, size: DesignTokens.iconMd),
        selectedIcon: const Icon(
          LucideIcons.calendarCheck,
          size: DesignTokens.iconMd,
        ),
        label: l10n.navReservations,
      ),
      NavigationDestination(
        icon: const Icon(LucideIcons.chartColumn, size: DesignTokens.iconMd),
        selectedIcon: const Icon(
          LucideIcons.chartColumn,
          size: DesignTokens.iconMd,
        ),
        label: l10n.navReports,
      ),
    ];

    if (canManageUsers || canManageSettings) {
      destinations.add(
        NavigationDestination(
          icon: const Icon(LucideIcons.users, size: DesignTokens.iconMd),
          selectedIcon: const Icon(
            LucideIcons.users,
            size: DesignTokens.iconMd,
          ),
          label: l10n.navUsers,
        ),
      );
    }

    return destinations;
  }

  void _selectTab(int index, AuthState authState) {
    final pages = _buildPages(authState);
    if (index >= pages.length) return;
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _invokePay() {
    if (_index != 1) {
      setState(() => _index = 1);
      WidgetsBinding.instance.addPostFrameCallback((_) => _payAction?.call());
    } else {
      _payAction?.call();
    }
  }

  void _invokeFocusSearch() {
    if (_index != 1) {
      setState(() => _index = 1);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusSearchAction?.call(),
      );
    } else {
      _focusSearchAction?.call();
    }
  }

  List<NavigationDestination> _destinations(AppLocalizations l10n) => [
    NavigationDestination(
      icon: const Icon(LucideIcons.layoutDashboard, size: DesignTokens.iconMd),
      selectedIcon: const Icon(
        LucideIcons.layoutDashboard,
        size: DesignTokens.iconMd,
      ),
      label: l10n.navDashboard,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.shoppingCart, size: DesignTokens.iconMd),
      selectedIcon: const Icon(
        LucideIcons.shoppingCart,
        size: DesignTokens.iconMd,
      ),
      label: l10n.navPos,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.package, size: DesignTokens.iconMd),
      selectedIcon: const Icon(LucideIcons.package, size: DesignTokens.iconMd),
      label: l10n.navInventory,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.calendarCheck, size: DesignTokens.iconMd),
      selectedIcon: const Icon(
        LucideIcons.calendarCheck,
        size: DesignTokens.iconMd,
      ),
      label: l10n.navReservations,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.chartColumn, size: DesignTokens.iconMd),
      selectedIcon: const Icon(
        LucideIcons.chartColumn,
        size: DesignTokens.iconMd,
      ),
      label: l10n.navReports,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.users, size: DesignTokens.iconMd),
      selectedIcon: const Icon(LucideIcons.users, size: DesignTokens.iconMd),
      label: l10n.navUsers,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.settings, size: DesignTokens.iconMd),
      selectedIcon: const Icon(LucideIcons.settings, size: DesignTokens.iconMd),
      label: l10n.navSettings,
    ),
  ];

  List<NavigationRailDestination> _railDestinations(
    AppLocalizations l10n,
    AuthState authState,
  ) => _buildDestinations(l10n, authState)
      .map(
        (d) => NavigationRailDestination(
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          label: Text(d.label, style: const TextStyle(fontSize: 12)),
        ),
      )
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile =
        MediaQuery.sizeOf(context).width < DesignTokens.breakpointMobile;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final pages = _buildPages(authState);
        final destinations = _buildDestinations(l10n, authState);
        final railDestinations = _railDestinations(l10n, authState);

        if (_index >= pages.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _index = 0);
          });
        }

        final shortcuts = Shortcuts(
          shortcuts: {
            LogicalKeySet(LogicalKeyboardKey.f2): const _FocusSearchIntent(),
            LogicalKeySet(LogicalKeyboardKey.f9): const _PayIntent(),
          },
          child: Actions(
            actions: {
              _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
                onInvoke: (_) {
                  _invokeFocusSearch();
                  return null;
                },
              ),
              _PayIntent: CallbackAction<_PayIntent>(
                onInvoke: (_) {
                  _invokePay();
                  return null;
                },
              ),
            },
            child: Focus(
              autofocus: true,
              child: _index < pages.length
                  ? pages[_index]
                  : const SizedBox.shrink(),
            ),
          ),
        );

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final trailing = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: isDark ? l10n.lightMode : l10n.darkMode,
              icon: Icon(
                isDark ? LucideIcons.sun : LucideIcons.moon,
                size: DesignTokens.iconMd,
              ),
              onPressed: () => AppThemeScope.toggle(context),
            ),
            IconButton(
              tooltip: l10n.changeLanguage,
              icon: const Icon(LucideIcons.globe, size: DesignTokens.iconMd),
              onPressed: () => AppLocaleScope.toggle(context),
            ),
            IconButton(
              tooltip: l10n.logout,
              icon: const Icon(LucideIcons.logOut, size: DesignTokens.iconMd),
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
            if (isMobile)
              IconButton(
                tooltip: l10n.branchesTitle,
                icon: const Icon(
                  LucideIcons.gitBranch,
                  size: DesignTokens.iconMd,
                ),
                onPressed: () => context.go('/branches'),
              ),
          ],
        );

        if (isMobile) {
          return Scaffold(
            body: shortcuts,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => _selectTab(i, authState),
              destinations: destinations,
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => _selectTab(i, authState),
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.only(top: DesignTokens.space4),
                  child: PharmaLogo(size: 32),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space4,
                      ),
                      child: trailing,
                    ),
                  ),
                ),
                destinations: railDestinations,
              ),
              const VerticalDivider(thickness: 1, width: 1),
              Expanded(child: shortcuts),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({
    required this.isDark,
    required this.onToggleTheme,
    required this.onToggleLocale,
    required this.onLogout,
    required this.onBranches,
    required this.onSearchTap,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLocale;
  final VoidCallback onLogout;
  final VoidCallback onBranches;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.pureWhite;
    final border = isDark ? AppColors.darkBorder : AppColors.borderLight;
    final pillBg = isDark ? AppColors.darkCard : AppColors.cloudWhite;

    return BlocBuilder<ActivePharmacyCubit, ActivePharmacyState>(
      builder: (context, pharmacyState) {
        return BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            String userInitials = 'أع';
            if (authState is AuthAuthenticated) {
              final name = authState.user.name;
              final parts = name.trim().split(RegExp(r'\s+'));
              if (parts.length >= 2) {
                userInitials = '${parts.first[0]}${parts.last[0]}'
                    .toUpperCase();
              } else if (parts.isNotEmpty && parts.first.isNotEmpty) {
                userInitials = parts.first[0].toUpperCase();
              }
            }

            return Container(
              height: 64,
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.space5,
              ),
              decoration: BoxDecoration(
                color: surface,
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: onBranches,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space3,
                        vertical: DesignTokens.space2,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusMd,
                        ),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.store,
                            size: DesignTokens.iconSm,
                            color: AppColors.electricTeal,
                          ),
                          const SizedBox(width: DesignTokens.space2),
                          Text(
                            pharmacyState.active?.name ?? l10n.myPharmacy,
                            style: const TextStyle(
                              fontWeight: DesignTokens.weightBold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: DesignTokens.space1),
                          const Icon(
                            LucideIcons.chevronDown,
                            size: DesignTokens.iconSm,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space4),
                  Expanded(
                    child: InkWell(
                      onTap: () => context.go('/search-insights'),
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMd,
                      ),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.space4,
                        ),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusMd,
                          ),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.search,
                              size: DesignTokens.iconSm,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: DesignTokens.space2),
                            Text(
                              l10n.globalSearchHint,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space4),
                  IconButton(
                    tooltip: isDark ? l10n.lightMode : l10n.darkMode,
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark ? LucideIcons.sun : LucideIcons.moon,
                      size: DesignTokens.iconMd,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.changeLanguage,
                    onPressed: onToggleLocale,
                    icon: const Icon(
                      LucideIcons.globe,
                      size: DesignTokens.iconMd,
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        tooltip: l10n.notifications,
                        onPressed: () {},
                        icon: const Icon(
                          LucideIcons.bell,
                          size: DesignTokens.iconMd,
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.errorCoral,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: DesignTokens.space2),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'logout') onLogout();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.logOut,
                              size: DesignTokens.iconSm,
                            ),
                            const SizedBox(width: DesignTokens.space2),
                            Text(l10n.logout),
                          ],
                        ),
                      ),
                    ],
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.midnightNavy,
                      child: Text(
                        userInitials,
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 12,
                          fontWeight: DesignTokens.weightBold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
