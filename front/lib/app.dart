import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/app_theme.dart';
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

  late final List<Widget> _pages = [
    const DashboardScreen(),
    PosScreen(
      onPayActionReady: (action) => _payAction = action,
      onFocusSearchReady: (action) => _focusSearchAction = action,
    ),
    const InventoryScreen(),
    const ReservationsScreen(),
    const ReportsScreen(),
    const UsersSettingsScreen(),
  ];

  void _selectTab(int index) {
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
    const NavigationDestination(
      icon: Icon(LucideIcons.house),
      selectedIcon: Icon(LucideIcons.house),
      label: 'الرئيسية',
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.shoppingCart),
      selectedIcon: const Icon(LucideIcons.shoppingCart),
      label: l10n.navPos,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.package),
      selectedIcon: const Icon(LucideIcons.package),
      label: l10n.navInventory,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.calendarCheck),
      selectedIcon: const Icon(LucideIcons.calendarCheck),
      label: l10n.navReservations,
    ),
    NavigationDestination(
      icon: const Icon(LucideIcons.chartColumn),
      selectedIcon: const Icon(LucideIcons.chartColumn),
      label: l10n.navReports,
    ),
    const NavigationDestination(
      icon: Icon(LucideIcons.settings),
      selectedIcon: Icon(LucideIcons.settings),
      label: 'الإعدادات',
    ),
  ];

  List<NavigationRailDestination> _railDestinations(AppLocalizations l10n) =>
      _destinations(l10n)
          .map(
            (d) => NavigationRailDestination(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: Text(d.label),
            ),
          )
          .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;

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
          child: _index < _pages.length
              ? _pages[_index]
              : const SizedBox.shrink(),
        ),
      ),
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trailing = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => AppThemeScope.toggle(context),
        ),
        IconButton(
          tooltip: 'Language',
          icon: const Icon(Icons.language),
          onPressed: () => AppLocaleScope.toggle(context),
        ),
        IconButton(
          tooltip: l10n.logout,
          icon: const Icon(Icons.logout),
          onPressed: () => context.read<AuthCubit>().logout(),
        ),
        if (isMobile)
          IconButton(
            tooltip: l10n.branchesTitle,
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: () => context.go('/branches'),
          ),
      ],
    );

    if (isMobile) {
      return Scaffold(
        appBar: AppBar(
          title: BlocBuilder<ActivePharmacyCubit, ActivePharmacyState>(
            builder: (context, state) {
              return Text(
                state.active?.name ?? 'صيدليتي',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              );
            },
          ),
          actions: [trailing],
        ),
        body: shortcuts,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index > 4 ? 0 : _index,
          onDestinationSelected: _selectTab,
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          indicatorColor: AppColors.softMint,
          destinations: _destinations(l10n).take(5).toList(growable: false),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: true,
            minExtendedWidth: 220,
            selectedIndex: _index,
            backgroundColor: AppColors.midnightNavy,
            indicatorColor: AppColors.electricTeal,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            selectedIconTheme: const IconThemeData(color: AppColors.pureWhite),
            unselectedIconTheme: const IconThemeData(
              color: AppColors.darkTextSecondary,
            ),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.pureWhite,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelTextStyle: const TextStyle(
              color: AppColors.darkTextSecondary,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            leading: const Padding(
              padding: EdgeInsets.fromLTRB(12, 20, 12, 24),
              child: PharmaLogo(size: 32, darkBackground: true),
            ),
            destinations: _railDestinations(l10n),
            onDestinationSelected: _selectTab,
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: BlocBuilder<ShiftCubit, ShiftState>(
                    builder: (context, shiftState) {
                      final currentShift = shiftState.currentShift;
                      final isShiftOpen = currentShift != null;
                      final shiftStartTime =
                          currentShift?['opened_at'] as String?;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavyLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.electricTeal.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isShiftOpen
                                        ? AppColors.successGreen
                                        : AppColors.errorCoral,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isShiftOpen ? 'الشفت مفتوح' : 'الشفت مغلق',
                                  style: const TextStyle(
                                    color: AppColors.pureWhite,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (isShiftOpen && shiftStartTime != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'منذ ${_formatDisplayTime(shiftStartTime)}',
                                style: const TextStyle(
                                  color: AppColors.darkTextSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                _DesktopTopBar(
                  isDark: isDark,
                  onToggleTheme: () => AppThemeScope.toggle(context),
                  onToggleLocale: () => AppLocaleScope.toggle(context),
                  onLogout: () => context.read<AuthCubit>().logout(),
                  onBranches: () => context.go('/branches'),
                  onSearchTap: _invokeFocusSearch,
                ),
                Expanded(child: shortcuts),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDisplayTime(String iso) {
    if (iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso);
      final hour = dt.hour;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'م' : 'ص';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$displayHour:$minute $period';
    } catch (_) {
      return '';
    }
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
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: surface,
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: onBranches,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 18,
                            color: AppColors.electricTeal,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            pharmacyState.active?.name ?? 'صيدليتي',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: onSearchTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'البحث في النظام... (F2)',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                  ),
                  IconButton(
                    tooltip: 'تغيير اللغة',
                    onPressed: onToggleLocale,
                    icon: const Icon(Icons.language_rounded),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        tooltip: 'الإشعارات',
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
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
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'logout') onLogout();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'logout',
                        child: Text('تسجيل الخروج'),
                      ),
                    ],
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.midnightNavy,
                      child: Text(
                        userInitials,
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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
