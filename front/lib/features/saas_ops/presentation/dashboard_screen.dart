import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/pharma_illustrations.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/features/saas_ops/presentation/dashboard_charts.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _period = 'today';
  String? _from;
  String? _to;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final cubit = context.read<SaasOpsCubit>();
    cubit.loadDashboard(_period, from: _from, to: _to);
    cubit.loadActivityLogs();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated && auth.user.role == 'owner') {
      cubit.loadOwnerWorkspace(_period);
    }
    context.read<ShiftCubit>().loadCashbox();
    context.read<ShiftCubit>().loadCurrentShift();
  }

  Future<void> _custom() async {
    final range = await pickCustomPeriod(context);
    if (range == null || !mounted) return;
    setState(() {
      _period = 'custom';
      _from = range.from;
      _to = range.to;
    });
    _load();
  }

  Future<void> _closeShift() async {
    final shiftCubit = context.read<ShiftCubit>();
    final currentShift = shiftCubit.state.currentShift;
    if (currentShift == null) return;
    final shiftId = currentShift['id'] as int?;
    if (shiftId == null) return;

    final input = await _showActualCashDialog();
    if (input == null || !mounted) return;
    final actual = double.tryParse(input.actual.replaceAll(',', ''));
    if (actual == null) return;

    try {
      await shiftCubit.closeShift(shiftId, actual, input.notes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).shiftClosedSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context).errorPrefix}: ${userMessageOf(e)}')),
        );
      }
    }
  }

  Future<({String actual, String? notes})?> _showActualCashDialog() async {
    final controller = TextEditingController();
    final notesController = TextEditingController();
    final l10n = AppLocalizations.of(context);
    return showDialog<({String actual, String? notes})>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.closeShift),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المبلغ الفعلي في الصندوق (ج.م)',
                hintText: 'مثال: 8750.00',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'سبب الفرق (مطلوب لو في عجز أو زيادة)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              actual: controller.text,
              notes: notesController.text.trim().isEmpty
                  ? null
                  : notesController.text.trim(),
            )),
            child: Text(l10n.confirmCloseShift),
          ),
        ],
      ),
    );
  }

  void _navigateToInventory({String? filter}) {
    context.go('/inventory');
  }

  void _navigateToReports({String? type}) {
    context.go('/reports');
  }

  void _navigateToPOS() {
    context.go('/pos');
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isOwner = authState is AuthAuthenticated && authState.user.role == 'owner';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocListener(
      listeners: [
        BlocListener<ShiftCubit, ShiftState>(
          listenWhen: (p, c) => p.currentShift != c.currentShift,
          listener: (context, state) {},
        ),
      ],
      child: BlocBuilder<SaasOpsCubit, SaasOpsState>(
        buildWhen: (p, c) =>
            p.section('dashboard') != c.section('dashboard') ||
            p.section('owner') != c.section('owner') ||
            p.section('activityLogs') != c.section('activityLogs') ||
            p.loadingKey != c.loadingKey ||
            p.errorKey != c.errorKey,
        builder: (context, saasState) {
          final data = asMap(saasState.section('dashboard'));
          final activities = asList(saasState.section('activityLogs'), (m) => m);
          final loading = saasState.isLoading('dashboard') && data.isEmpty;

          return BlocBuilder<ShiftCubit, ShiftState>(
            buildWhen: (p, c) =>
                p.cashbox != c.cashbox || p.currentShift != c.currentShift,
            builder: (context, shiftState) {
              if (loading) {
                return _buildLoadingSkeleton(isMobile, isDark);
              }

              final cashbox = shiftState.cashbox ?? {};
              final currentShift = shiftState.currentShift;
              final isShiftOpen = currentShift != null;
              final shiftStartTime = currentShift?['opened_at'] as String?;
              final cashboxBalance = asDoubleOr(cashbox['balance'], 0.0);

              return RefreshIndicator(
                onRefresh: () async => _load(),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(DesignTokens.screenPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroBanner(
                              isDark: isDark,
                              isMobile: isMobile,
                              period: _period,
                              onPeriodChanged: (v) {
                                setState(() {
                                  _period = v;
                                  _from = null;
                                  _to = null;
                                });
                                _load();
                              },
                              onCustom: _custom,
                              onRefresh: _load,
                              l10n: l10n,
                            ),
                            SizedBox(height: DesignTokens.sectionGap),
                            if (saasState.errorKey == 'dashboard' && data.isEmpty)
                              ErrorState.generic(
                                 message: saasState.errorMessage ?? l10n.errorLoading,
                                onRetry: _load,
                              )
                            else ...[
                              _KpiGrid(
                                data: data,
                                isMobile: isMobile,
                                isDark: isDark,
                                onKpiTap: _handleKpiTap,
                              ),
                              SizedBox(height: DesignTokens.sectionGap),
                              _ChartsAndAlertsSection(
                                data: data,
                                isMobile: isMobile,
                                isDark: isDark,
                              ),
                              SizedBox(height: DesignTokens.sectionGap),
                              _BottomSection(
                                data: data,
                                activities: activities,
                                cashboxBalance: cashboxBalance,
                                isShiftOpen: isShiftOpen,
                                shiftStartTime: shiftStartTime,
                                onCloseShift: _closeShift,
                                isMobile: isMobile,
                                isDark: isDark,
                              ),
                              if (isOwner) ...[
                                SizedBox(height: DesignTokens.sectionGap),
                                _OwnerCard(
                                  ownerData: asMap(saasState.section('owner')),
                                  isDark: isDark,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _handleKpiTap(String kpiType) {
    switch (kpiType) {
      case 'today_sales':
        _navigateToPOS();
        break;
      case 'products_count':
        _navigateToInventory(filter: 'all');
        break;
      case 'expected_profit':
        _navigateToReports(type: 'profit');
        break;
      case 'active_reservations':
        context.go('/reservations');
        break;
      case 'low_stock':
        _navigateToInventory(filter: 'low_stock');
        break;
      case 'expiring':
        _navigateToInventory(filter: 'near_expiry');
        break;
    }
  }

  Widget _buildLoadingSkeleton(bool isMobile, bool isDark) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(DesignTokens.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonHeroBanner(isDark: isDark, isMobile: isMobile),
                SizedBox(height: DesignTokens.sectionGap),
                _SkeletonKpiGrid(isMobile: isMobile),
                SizedBox(height: DesignTokens.sectionGap),
                _SkeletonChartsAndAlerts(isMobile: isMobile),
                SizedBox(height: DesignTokens.sectionGap),
                _SkeletonBottomSection(isMobile: isMobile),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonHeroBanner extends StatelessWidget {
  final bool isDark;
  final bool isMobile;

  const _SkeletonHeroBanner({required this.isDark, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [Color(0xFFE7F8F5), Color(0xFFF6FCFB)],
        ),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.electricTeal.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          SkeletonLoader.circular(size: isMobile ? 58 : 88),
          SizedBox(width: isMobile ? 12 : 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: double.infinity * 0.6, height: isMobile ? 22 : 28),
                SizedBox(height: DesignTokens.space2),
                SkeletonLoader(width: double.infinity * 0.4, height: 16),
              ],
            ),
          ),
          if (!isMobile) ...[
            SizedBox(width: 16),
            SkeletonLoader(width: 140, height: 40, borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
            SizedBox(width: 8),
            SkeletonLoader(width: 40, height: 40, borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
          ],
        ],
      )
    );
  }
}

class _SkeletonKpiGrid extends StatelessWidget {
  final bool isMobile;

  const _SkeletonKpiGrid({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(
        children: [
          SkeletonKpiCard(),
          SizedBox(height: DesignTokens.space3),
          Row(
            children: [
              Expanded(child: SkeletonKpiCard()),
              SizedBox(width: DesignTokens.space3),
              Expanded(child: SkeletonKpiCard()),
            ],
          ),
          SizedBox(height: DesignTokens.space3),
          SkeletonKpiCard(),
        ],
      );
    }

    return Row(
      children: List.generate(4, (i) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 3 ? DesignTokens.space3 : 0),
            child: SkeletonKpiCard(),
          ),
        );
      }),
    );
  }
}

class _SkeletonChartsAndAlerts extends StatelessWidget {
  final bool isMobile;

  const _SkeletonChartsAndAlerts({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(
        children: [
          SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 2),
          SizedBox(height: DesignTokens.space3),
          SkeletonChart(),
          SizedBox(height: DesignTokens.space3),
          SkeletonChart(height: 180),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: SkeletonChart()),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: SkeletonChart(height: 180)),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 2)),
      ],
    );
  }
}

class _SkeletonBottomSection extends StatelessWidget {
  final bool isMobile;

  const _SkeletonBottomSection({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(
        children: [
          SkeletonCard(hasImage: false, hasAction: true, subtitleLines: 4),
          SizedBox(height: DesignTokens.space3),
          SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 5),
          SizedBox(height: DesignTokens.space3),
          SkeletonCard(hasImage: true, hasAction: false, subtitleLines: 2),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 5)),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: SkeletonCard(hasImage: false, hasAction: true, subtitleLines: 4)),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: SkeletonCard(hasImage: true, hasAction: false, subtitleLines: 2)),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.isDark,
    required this.isMobile,
    required this.period,
    required this.onPeriodChanged,
    required this.onCustom,
    required this.onRefresh,
    required this.l10n,
  });

  final bool isDark;
  final bool isMobile;
  final String period;
  final ValueChanged<String> onPeriodChanged;
  final VoidCallback onCustom;
  final VoidCallback onRefresh;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [Color(0xFFE7F8F5), Color(0xFFF6FCFB)],
        ),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.electricTeal.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          HeroPharmacyIllustration(height: isMobile ? 58 : 88),
          SizedBox(width: isMobile ? 12 : 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.welcomeTitle,
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: DesignTokens.weightExtraBold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.midnightNavy,
                  ),
                ),
                SizedBox(height: DesignTokens.space2),
                Text(
                  l10n.welcomeSubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!isMobile) ...[
            SizedBox(width: 16),
            _PeriodDropdown(
              period: period,
              onChanged: onPeriodChanged,
              onCustom: onCustom,
            ),
            SizedBox(width: 8),
            IconButton(
              onPressed: onRefresh,
              tooltip: l10n.refreshTooltip,
              icon: Icon(LucideIcons.refreshCw, size: DesignTokens.iconMd),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodDropdown extends StatelessWidget {
  const _PeriodDropdown({
    required this.period,
    required this.onChanged,
    required this.onCustom,
  });

  final String period;
  final ValueChanged<String> onChanged;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space1),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: ['today', 'week', 'month', 'custom'].contains(period)
              ? period
              : 'today',
          icon: Icon(LucideIcons.chevronDown, size: DesignTokens.iconSm),
          items: const [
            DropdownMenuItem(value: 'today', child: Text('اليوم')),
            DropdownMenuItem(value: 'week', child: Text('آخر 7 أيام')),
            DropdownMenuItem(value: 'month', child: Text('هذا الشهر')),
            DropdownMenuItem(value: 'custom', child: Text('فترة مخصصة')),
          ],
          onChanged: (v) {
            if (v == null) return;
            if (v == 'custom') {
              onCustom();
            } else {
              onChanged(v);
            }
          },
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.data,
    required this.isMobile,
    required this.isDark,
    required this.onKpiTap,
  });

  final Map<String, dynamic> data;
  final bool isMobile;
  final bool isDark;
  final void Function(String) onKpiTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kpis = asMap(data['kpis']);
    final inventory = asMap(data['inventory']);
    final period = asMap(data['period']);
    final periodSales = asDoubleOr(kpis['total_sales'], 0.0);
    final salesChange = asDouble(kpis['sales_change_percent']);
    final productsCount = asIntOr(inventory['products_count'], 0);
    final grossProfit = asDoubleOr(kpis['gross_profit'], 0.0);
    final activeReservations = asIntOr(data['active_reservations'], 0);
    final lowStock = asIntOr(inventory['low_stock_count'], 0);
    final expiring = asIntOr(inventory['near_expiry_30d_count'], 0);
    final from = '${period['from'] ?? ''}';
    final isSingleDay = from.length >= 10 &&
        from.substring(0, 10) == '${period['to'] ?? ''}'.padRight(10).substring(0, 10);

    final cards = [
      _KpiCardData(
        key: 'today_sales',
        title: isSingleDay ? l10n.salesToday : 'المبيعات',
        value: formatCurrency(periodSales),
        trend: salesChange == null
            ? null
            : '${salesChange >= 0 ? '+' : ''}${salesChange.toStringAsFixed(1)}%',
        trendUp: (salesChange ?? 0) >= 0,
        icon: LucideIcons.shoppingCart,
        accent: AppColors.electricTeal,
        featuredOnMobile: true,
        onTap: () => onKpiTap('today_sales'),
      ),
      _KpiCardData(
        key: 'products_count',
        title: l10n.kpiProductsCount,
        value: formatNumber(productsCount),
        icon: LucideIcons.package,
        accent: AppColors.skyBlue,
        onTap: () => onKpiTap('products_count'),
      ),
      _KpiCardData(
        key: 'expected_profit',
        title: l10n.kpiExpectedProfit,
        value: formatCurrency(grossProfit),
        icon: LucideIcons.trendingUp,
        accent: AppColors.warningAmber,
        onTap: () => onKpiTap('expected_profit'),
      ),
      _KpiCardData(
        key: 'active_reservations',
        title: l10n.kpiActiveReservations,
        value: formatNumber(activeReservations),
        icon: LucideIcons.calendarCheck,
        accent: AppColors.electricTeal,
        onTap: () => onKpiTap('active_reservations'),
      ),
    ];

    final alertCards = [
      _AlertKpiCardData(
        key: 'low_stock',
        title: l10n.lowStockTitle,
        count: lowStock,
        icon: LucideIcons.alertTriangle,
        color: AppColors.warningAmber,
        onTap: () => onKpiTap('low_stock'),
      ),
      _AlertKpiCardData(
        key: 'expiring',
        title: l10n.nearExpiryTitle,
        count: expiring,
        icon: LucideIcons.clock,
        color: AppColors.errorCoral,
        onTap: () => onKpiTap('expiring'),
      ),
    ];

    if (isMobile) {
      return Column(
        children: [
          _KpiCard(item: cards[0], isDark: isDark, featured: true),
          SizedBox(height: DesignTokens.space3),
          Row(
            children: [
              Expanded(child: _KpiCard(item: cards[1], isDark: isDark)),
              SizedBox(width: DesignTokens.space3),
              Expanded(child: _KpiCard(item: cards[3], isDark: isDark)),
            ],
          ),
          SizedBox(height: DesignTokens.space3),
          _KpiCard(item: cards[2], isDark: isDark),
          SizedBox(height: DesignTokens.space3),
          Row(
            children: [
              Expanded(child: _AlertKpiCard(item: alertCards[0], isDark: isDark)),
              SizedBox(width: DesignTokens.space3),
              Expanded(child: _AlertKpiCard(item: alertCards[1], isDark: isDark)),
            ],
          ),
        ],
      );
    }

    final rowChildren = <Widget>[];
    for (int i = 0; i < cards.length; i++) {
      rowChildren.add(Expanded(child: _KpiCard(item: cards[i], isDark: isDark)));
      if (i < cards.length - 1) {
        rowChildren.add(SizedBox(width: DesignTokens.space3));
      }
    }
    rowChildren.add(SizedBox(width: DesignTokens.space3));
    rowChildren.add(Expanded(child: _AlertKpiCard(item: alertCards[0], isDark: isDark)));
    rowChildren.add(SizedBox(width: DesignTokens.space3));
    rowChildren.add(Expanded(child: _AlertKpiCard(item: alertCards[1], isDark: isDark)));

    return Row(children: rowChildren);
  }
}

class _KpiCardData {
  const _KpiCardData({
    required this.key,
    required this.title,
    required this.value,
    this.trend,
    this.trendUp = true,
    required this.icon,
    required this.accent,
    this.featuredOnMobile = false,
    required this.onTap,
  });

  final String key;
  final String title;
  final String value;

  /// Change vs the previous period; null when there is no real comparison.
  final String? trend;
  final bool trendUp;
  final IconData icon;
  final Color accent;
  final bool featuredOnMobile;
  final VoidCallback onTap;
}

class _AlertKpiCardData {
  const _AlertKpiCardData({
    required this.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String key;
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.item,
    required this.isDark,
    this.featured = false,
  });

  final _KpiCardData item;
  final bool isDark;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final bg = featured
        ? null
        : (isDark ? AppColors.darkCard : AppColors.pureWhite);
    final textColor = featured
        ? AppColors.pureWhite
        : (isDark ? AppColors.darkTextPrimary : AppColors.midnightNavy);
    final subColor = featured
        ? AppColors.pureWhite.withValues(alpha: 0.85)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
      child: Container(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        decoration: BoxDecoration(
          color: bg,
          gradient: featured
              ? LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [AppColors.electricTeal, AppColors.tealDark],
                )
              : null,
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          border: Border.all(
            color: featured
                ? Colors.transparent
                : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          ),
          boxShadow: DesignTokens.cardElevation,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(DesignTokens.space2),
                  decoration: BoxDecoration(
                    color: featured
                        ? AppColors.pureWhite.withValues(alpha: 0.18)
                        : item.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  ),
                  child: Icon(
                    item.icon,
                    size: DesignTokens.iconMd,
                    color: featured ? AppColors.pureWhite : item.accent,
                  ),
                ),
                SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: DesignTokens.weightSemiBold,
                      color: subColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            Text(
              item.value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: DesignTokens.weightExtraBold,
                color: textColor,
              ),
            ),
            if (item.trend != null) ...[
              SizedBox(height: DesignTokens.space2),
              Row(
                children: [
                  Icon(
                    item.trendUp ? LucideIcons.trendingUp : LucideIcons.trendingDown,
                    size: 14,
                    color: featured
                        ? AppColors.pureWhite
                        : (item.trendUp ? AppColors.successGreen : AppColors.errorCoral),
                  ),
                  SizedBox(width: DesignTokens.space1),
                  Text(
                    '${item.trend} عن الفترة السابقة',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: DesignTokens.weightBold,
                      color: featured
                          ? AppColors.pureWhite
                          : (item.trendUp ? AppColors.successGreen : AppColors.errorCoral),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertKpiCard extends StatelessWidget {
  const _AlertKpiCard({
    required this.item,
    required this.isDark,
  });

  final _AlertKpiCardData item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
      child: Container(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        decoration: BoxDecoration(
          color: isDark
              ? item.color.withValues(alpha: 0.15)
              : item.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          border: Border.all(
            color: item.color.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(item.icon, size: 18, color: item.color),
                SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: DesignTokens.weightSemiBold,
                      color: item.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            Text(
              '${item.count}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: DesignTokens.weightExtraBold,
                color: item.color,
              ),
            ),
            SizedBox(height: DesignTokens.space2),
            Text(
              item.count == 1
                  ? l10n.alertItemNeedsAction
                  : l10n.alertItemsNeedAction,
              style: TextStyle(
                fontSize: 12,
                fontWeight: DesignTokens.weightMedium,
                color: item.color.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartsAndAlertsSection extends StatelessWidget {
  const _ChartsAndAlertsSection({
    required this.data,
    required this.isMobile,
    required this.isDark,
  });

  final Map<String, dynamic> data;
  final bool isMobile;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final weeklySales = asList(data['weekly_sales'], (m) => m);
    final paymentMethods = asList(data['payment_methods'], (m) => m);
    final inventory = asMap(data['inventory']);
    final todaySalesShort = formatShortCurrency(asDoubleOr(asMap(data['kpis'])['total_sales'], 0.0));
    final lowStock = asIntOr(inventory['low_stock_count'], 0);
    final expiring = asIntOr(inventory['near_expiry_30d_count'], 0);

    final barCard = Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: WeeklySalesBarChart(
          thisWeek: _extractWeekData(weeklySales, 'this_week'),
          lastWeek: _extractWeekData(weeklySales, 'last_week'),
        ),
      ),
    );
    final donutCard = Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: PaymentMethodsDonutChart(
          totalLabel: todaySalesShort,
          segments: _extractPaymentSegments(paymentMethods),
          labels: [for (final m in paymentMethods) '${m['label'] ?? m['method'] ?? ''}'],
        ),
      ),
    );
    final alertsCard = _AlertsCard(
      lowStock: lowStock,
      expiring: expiring,
      isDark: isDark,
    );

    if (isMobile) {
      return Column(
        children: [
          alertsCard,
          SizedBox(height: DesignTokens.space3),
          barCard,
          SizedBox(height: DesignTokens.space3),
          donutCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: barCard),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: donutCard),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: alertsCard),
      ],
    );
  }

  List<double> _extractWeekData(List<Map<String, dynamic>> weeklySales, String key) {
    if (weeklySales.isEmpty) {
      return List.filled(7, 0.0);
    }
    final weekData = weeklySales.firstWhere(
      (w) => w['period'] == key,
      orElse: () => <String, dynamic>{},
    );
    if (weekData.isEmpty) {
      return List.filled(7, 0.0);
    }
    final days = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];
    return days.map((d) => asDoubleOr(weekData[d], 0.0)).toList();
  }

  List<(double, Color)> _extractPaymentSegments(List<Map<String, dynamic>> paymentMethods) {
    if (paymentMethods.isEmpty) {
      return const [];
    }
    return paymentMethods.map((m) {
      final fraction = asDoubleOr(m['fraction'], 0.0);
      final colorName = m['color'] as String? ?? 'teal';
      return (fraction, _colorFromName(colorName));
    }).toList();
  }

  Color _colorFromName(String name) {
    switch (name) {
      case 'teal':
        return AppColors.electricTeal;
      case 'sky':
        return AppColors.skyBlue;
      case 'mint':
        return AppColors.softMint;
      case 'amber':
        return AppColors.warningAmber;
      case 'coral':
        return AppColors.errorCoral;
      default:
        return AppColors.electricTeal;
    }
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({
    required this.lowStock,
    required this.expiring,
    required this.isDark,
  });

  final int lowStock;
  final int expiring;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.triangleAlert, color: AppColors.errorCoral, size: DesignTokens.iconMd),
                SizedBox(width: DesignTokens.space2),
                Text(
                  l10n.inventoryAlerts,
                  style: TextStyle(fontWeight: DesignTokens.weightExtraBold, fontSize: 15),
                ),
                Spacer(),
                if (lowStock > 0 || expiring > 0)
                  TextButton.icon(
                    onPressed: () => context.go('/inventory'),
                    icon: Icon(LucideIcons.arrowLeft, size: DesignTokens.iconSm),
                    label: Text(l10n.recentActivities),
                  ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            _AlertTile(
              count: '$lowStock',
              label: 'منتجات منخفضة المخزون',
              color: AppColors.warningAmber,
              icon: LucideIcons.alertTriangle,
              isDark: isDark,
              onTap: lowStock > 0 ? () => context.go('/inventory') : null,
            ),
            SizedBox(height: DesignTokens.space2),
            _AlertTile(
              count: '$expiring',
              label: 'منتج منتهي الصلاحية قريباً',
              color: AppColors.errorCoral,
              icon: LucideIcons.clock,
              isDark: isDark,
              onTap: expiring > 0 ? () => context.go('/inventory') : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.count,
    required this.label,
    required this.color,
    required this.icon,
    required this.isDark,
    this.onTap,
  });

  final String count;
  final String label;
  final Color color;
  final IconData icon;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: Container(
        padding: EdgeInsets.all(DesignTokens.space3),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(DesignTokens.space2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
              ),
              child: Icon(icon, size: DesignTokens.iconMd, color: color),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 13, fontWeight: DesignTokens.weightSemiBold),
                  ),
                  SizedBox(height: DesignTokens.space1),
                  Text(
                    '$count ${count == '1' ? 'عنصر' : 'عناصر'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(LucideIcons.chevronLeft, size: DesignTokens.iconMd, color: color),
          ],
        ),
      ),
    );
  }
}

class _BottomSection extends StatelessWidget {
  const _BottomSection({
    required this.data,
    required this.activities,
    required this.cashboxBalance,
    required this.isShiftOpen,
    required this.shiftStartTime,
    required this.onCloseShift,
    required this.isMobile,
    required this.isDark,
  });

  final Map<String, dynamic> data;
  final List<Map<String, dynamic>> activities;
  final double cashboxBalance;
  final bool isShiftOpen;
  final String? shiftStartTime;
  final VoidCallback onCloseShift;
  final bool isMobile;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activitiesList = activities.isEmpty
        ? Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: DesignTokens.space6),
              child: Text(
                l10n.noRecentActivities,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          )
        : Column(
            children: activities
                .take(5)
                .map(
                  (a) => _ActivityRow(
                    icon: _iconForActivity(a['type'] as String? ?? ''),
                    text: a['description'] as String? ?? '',
                    time: _formatTime(a['created_at'] as String? ?? ''),
                  ),
                )
                .expand((w) => [w, Divider(height: DesignTokens.space3, thickness: 1)])
                .take(activities.take(5).length * 2 - 1)
                .toList(),
          );

    final activitiesWidget = Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.history, size: DesignTokens.iconMd, color: AppColors.electricTeal),
                SizedBox(width: DesignTokens.space2),
                Text(
                  l10n.recentActivities,
                  style: TextStyle(fontWeight: DesignTokens.weightExtraBold, fontSize: 15),
                ),
                Spacer(),
                if (activities.isNotEmpty)
                  TextButton(
                    onPressed: () => context.go('/reports'),
                    child: Text('عرض الكل'),
                  ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            activitiesList,
          ],
        ),
      ),
    );

    final shiftStatusText = isShiftOpen ? 'مفتوح' : 'مغلق';
    final shiftStatusColor = isShiftOpen ? AppColors.successGreen : AppColors.errorCoral;
    final shiftStatusBg = isShiftOpen
        ? AppColors.successGreen.withValues(alpha: 0.14)
        : AppColors.errorCoral.withValues(alpha: 0.14);

    final cashbox = Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'صندوق الكاشير',
                  style: TextStyle(fontWeight: DesignTokens.weightExtraBold, fontSize: 15),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: DesignTokens.space2, vertical: DesignTokens.space1),
                  decoration: BoxDecoration(
                    color: shiftStatusBg,
                    borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
                  ),
                  child: Text(
                    shiftStatusText,
                    style: TextStyle(
                      color: shiftStatusColor,
                      fontWeight: DesignTokens.weightBold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            Text(
              formatCurrency(cashboxBalance),
              style: TextStyle(fontSize: 24, fontWeight: DesignTokens.weightExtraBold),
            ),
            if (isShiftOpen && shiftStartTime != null) ...[
              SizedBox(height: DesignTokens.space2),
              Text(
                'منذ ${_formatDisplayTime(shiftStartTime!)}',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: DesignTokens.space3),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isShiftOpen ? onCloseShift : null,
                icon: Icon(LucideIcons.lock, size: DesignTokens.iconSm),
                label: Text(l10n.closeShift),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.midnightNavy,
                  foregroundColor: AppColors.pureWhite,
                  padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final promo = Container(
      padding: EdgeInsets.all(DesignTokens.cardPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [Color(0xFFE6F7F5), Color(0xFFF4FBFA)],
        ),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            child: Image.asset(
              'assets/images/heart_pill_3d.jpg',
              height: 82,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                LucideIcons.heart,
                size: 54,
                color: AppColors.electricTeal,
              ),
            ),
          ),
          SizedBox(height: DesignTokens.space3),
          Text(
            l10n.promoTitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: DesignTokens.weightExtraBold, fontSize: 14),
          ),
          SizedBox(height: DesignTokens.space1),
          Text(
            l10n.promoSubtitle,
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    if (isMobile) {
      return Column(
        children: [
          cashbox,
          SizedBox(height: DesignTokens.space3),
          activitiesWidget,
          SizedBox(height: DesignTokens.space3),
          promo,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: activitiesWidget),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: cashbox),
        SizedBox(width: DesignTokens.space3),
        Expanded(flex: 3, child: promo),
      ],
    );
  }

  IconData _iconForActivity(String type) {
    switch (type) {
      case 'sale':
        return LucideIcons.shoppingCart;
      case 'reservation':
        return LucideIcons.calendarCheck;
      case 'purchase':
      case 'receive':
        return LucideIcons.truck;
      case 'return':
        return LucideIcons.rotateCcw;
      case 'adjustment':
        return LucideIcons.minusCircle;
      default:
        return LucideIcons.info;
    }
  }

  String _formatTime(String iso) {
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

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.text,
    required this.time,
  });

  final IconData icon;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(DesignTokens.space1),
          decoration: BoxDecoration(
            color: AppColors.electricTeal.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
          ),
          child: Icon(icon, size: 16, color: AppColors.electricTeal),
        ),
        SizedBox(width: DesignTokens.space2),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, fontWeight: DesignTokens.weightSemiBold),
          ),
        ),
        Text(
          time,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.ownerData, required this.isDark});

  final Map<String, dynamic> ownerData;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(DesignTokens.space2),
                  decoration: BoxDecoration(
                    color: AppColors.electricTeal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  ),
                  child: Icon(LucideIcons.building2, color: AppColors.electricTeal, size: DesignTokens.iconMd),
                ),
                SizedBox(width: DesignTokens.space3),
                Expanded(
                    child: Text(
                      l10n.ownerSummary,
                    style: TextStyle(fontWeight: DesignTokens.weightBold),
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            for (final (label, value) in [
              ('الصيدليات النشطة', '${intOf(ownerData['active_pharmacies_count'])} / ${intOf(ownerData['pharmacies_count'])}'),
              ('إجمالي المبيعات', money(ownerData['total_sales'])),
              ('مجمل الربح', money(ownerData['gross_profit'])),
              ('المصروفات', money(ownerData['expenses'])),
              ('صافي التشغيل', money(ownerData['operating_result'])),
            ])
              Padding(
                padding: EdgeInsets.symmetric(vertical: DesignTokens.space1),
                child: Row(
                  children: [
                    Expanded(child: Text(label)),
                    Text(value, style: TextStyle(fontWeight: DesignTokens.weightBold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}