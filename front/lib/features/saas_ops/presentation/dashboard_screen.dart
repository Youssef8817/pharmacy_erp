import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/widgets/pharma_illustrations.dart';
import 'package:front/core/widgets/saas_widgets.dart';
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

    final actualText = await _showActualCashDialog();
    if (actualText == null || !mounted) return;
    final actual = double.tryParse(actualText.replaceAll(',', ''));
    if (actual == null) return;

    try {
      await shiftCubit.closeShift(shiftId, actual, null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إغلاق الوردية بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<String?> _showActualCashDialog() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إغلاق الوردية'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'المبلغ الفعلي في الصندوق (ج.م)',
            hintText: 'مثال: 8750.00',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('تأكيد الإغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isOwner =
        authState is AuthAuthenticated && authState.user.role == 'owner';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.sizeOf(context).width < 760;

    return MultiBlocListener(
      listeners: [
        BlocListener<ShiftCubit, ShiftState>(
          listenWhen: (p, c) => p.currentShift != c.currentShift,
          listener: (context, state) {
            // Shift state changes are reflected via BlocBuilder below
          },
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
                return const Scaffold(body: LoadingView());
              }

              final cashbox = shiftState.cashbox ?? {};
              final currentShift = shiftState.currentShift;
              final isShiftOpen = currentShift != null;
              final shiftStartTime = currentShift?['opened_at'] as String?;
              final cashboxBalance = asDoubleOr(cashbox['balance'], 0.0);

              return Scaffold(
                body: RefreshIndicator(
                  onRefresh: () async => _load(),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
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
                      ),
                      const SizedBox(height: 18),
                      if (saasState.errorKey == 'dashboard' && data.isEmpty)
                        ErrorView(
                          message: saasState.errorMessage ?? 'خطأ في التحميل',
                          onRetry: _load,
                        )
                      else ...[
                        _KpiGrid(data: data, isMobile: isMobile, isDark: isDark),
                        const SizedBox(height: 18),
                        _ChartsAndAlertsSection(
                          data: data,
                          isMobile: isMobile,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 18),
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
                          const SizedBox(height: 18),
                          _OwnerCard(
                            ownerData: asMap(saasState.section('owner')),
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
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
  });

  final bool isDark;
  final bool isMobile;
  final String period;
  final ValueChanged<String> onPeriodChanged;
  final VoidCallback onCustom;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [const Color(0xFFE7F8F5), const Color(0xFFF6FCFB)],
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
                  'مرحباً بك في نظام إدارة الصيدلية',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.midnightNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'كل ما تحتاجه لإدارة صيدليتك بذكاء وكفاءة',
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
            const SizedBox(width: 16),
            _PeriodDropdown(
              period: period,
              onChanged: onPeriodChanged,
              onCustom: onCustom,
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onRefresh,
              tooltip: 'تحديث',
              icon: const Icon(Icons.refresh_rounded),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: ['today', 'week', 'month', 'custom'].contains(period)
              ? period
              : 'today',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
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
  });

  final Map<String, dynamic> data;
  final bool isMobile;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final todaySales = asDoubleOr(data['today_sales'], 0.0);
    final productsCount = asIntOr(data['products_count'], 0);
    final expectedProfit = asDoubleOr(data['expected_profit'], 0.0);
    final activeReservations = asIntOr(data['active_reservations'], 0);

    final cards = [
      _KpiData(
        title: 'مبيعات اليوم',
        value: formatCurrency(todaySales),
        trend: '+15%',
        icon: Icons.shopping_cart_outlined,
        accent: AppColors.electricTeal,
        featuredOnMobile: true,
      ),
      _KpiData(
        title: 'المنتجات',
        value: formatNumber(productsCount),
        trend: '+2%',
        icon: Icons.inventory_2_outlined,
        accent: AppColors.skyBlue,
      ),
      _KpiData(
        title: 'صافي الربح المتوقع',
        value: formatCurrency(expectedProfit),
        trend: '+8%',
        icon: Icons.monetization_on_outlined,
        accent: AppColors.warningAmber,
      ),
      _KpiData(
        title: 'الحجوزات النشطة',
        value: formatNumber(activeReservations),
        trend: '+12%',
        icon: Icons.calendar_today_outlined,
        accent: AppColors.electricTeal,
      ),
    ];

    if (isMobile) {
      return Column(
        children: [
          _KpiCard(item: cards[0], isDark: isDark, featured: true),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _KpiCard(item: cards[1], isDark: isDark)),
              const SizedBox(width: 12),
              Expanded(child: _KpiCard(item: cards[3], isDark: isDark)),
            ],
          ),
          const SizedBox(height: 12),
          _KpiCard(item: cards[2], isDark: isDark),
        ],
      );
    }

    final rowChildren = <Widget>[];
    for (int i = 0; i < cards.length; i++) {
      rowChildren.add(Expanded(child: _KpiCard(item: cards[i], isDark: isDark)));
      if (i < cards.length - 1) {
        rowChildren.add(const SizedBox(width: 14));
      }
    }
    return Row(children: rowChildren);
  }
}

class _KpiData {
  const _KpiData({
    required this.title,
    required this.value,
    required this.trend,
    required this.icon,
    required this.accent,
    this.featuredOnMobile = false,
  });

  final String title;
  final String value;
  final String trend;
  final IconData icon;
  final Color accent;
  final bool featuredOnMobile;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.item,
    required this.isDark,
    this.featured = false,
  });

  final _KpiData item;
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        gradient: featured
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.electricTeal, AppColors.tealDark],
              )
            : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: featured
              ? Colors.transparent
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: featured
                      ? AppColors.pureWhite.withValues(alpha: 0.18)
                      : item.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.icon,
                  size: 18,
                  color: featured ? AppColors.pureWhite : item.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: subColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                size: 15,
                color: featured ? AppColors.pureWhite : AppColors.successGreen,
              ),
              const SizedBox(width: 4),
              Text(
                item.trend,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: featured ? AppColors.pureWhite : AppColors.successGreen,
                ),
              ),
            ],
          ),
        ],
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
    final todaySalesShort = formatShortCurrency(asDoubleOr(data['today_sales'], 0.0));
    final lowStock = asIntOr(data['low_stock_count'], 0);
    final expiring = asIntOr(data['expiring_count'], 0);

    final barCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: WeeklySalesBarChart(
          thisWeek: _extractWeekData(weeklySales, 'this_week'),
          lastWeek: _extractWeekData(weeklySales, 'last_week'),
        ),
      ),
    );
    final donutCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: PaymentMethodsDonutChart(
          totalLabel: todaySalesShort,
          segments: _extractPaymentSegments(paymentMethods),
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
          const SizedBox(height: 14),
          barCard,
          const SizedBox(height: 14),
          donutCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: barCard),
        const SizedBox(width: 14),
        Expanded(flex: 3, child: donutCard),
        const SizedBox(width: 14),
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.errorBgDark : AppColors.errorBgLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.errorCoral.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.triangleAlert, color: AppColors.errorCoral, size: 18),
              SizedBox(width: 8),
              Text(
                'تنبيهات المخزون',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _AlertTile(
            count: '$lowStock',
            label: 'منتجات منخفضة المخزون',
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _AlertTile(
            count: '$expiring',
            label: 'منتج منتهي الصلاحية قريباً',
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.count,
    required this.label,
    required this.isDark,
  });

  final String count;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            count,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppColors.errorCoral,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.chevron_left_rounded, size: 18),
        ],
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
    final activitiesList = activities.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'لا توجد أنشطة حديثة',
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
                .expand((w) => [w, const Divider(height: 18)])
                .take(activities.take(5).length * 2 - 1)
                .toList(),
          );

    final activitiesWidget = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.history_rounded, size: 18, color: AppColors.electricTeal),
                SizedBox(width: 8),
                Text(
                  'آخر الأنشطة',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 14),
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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'صندوق الكاشير',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: shiftStatusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    shiftStatusText,
                    style: TextStyle(
                      color: shiftStatusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              formatCurrency(cashboxBalance),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            if (isShiftOpen && shiftStartTime != null) ...[
              const SizedBox(height: 6),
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
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isShiftOpen ? onCloseShift : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.midnightNavy,
                  foregroundColor: AppColors.pureWhite,
                ),
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                label: const Text('إغلاق الوردية'),
              ),
            ),
          ],
        ),
      ),
    );

    final promo = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [AppColors.darkCard, AppColors.darkSurface]
              : [const Color(0xFFE6F7F5), const Color(0xFFF4FBFA)],
        ),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/heart_pill_3d.jpg',
              height: 82,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.favorite_rounded,
                size: 54,
                color: AppColors.electricTeal,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'صحة أفضل .. لحياة أجمل',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'مع صيدليتك الذكية',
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
          const SizedBox(height: 14),
          activitiesWidget,
          const SizedBox(height: 14),
          promo,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: activitiesWidget),
        const SizedBox(width: 14),
        Expanded(flex: 3, child: cashbox),
        const SizedBox(width: 14),
        Expanded(flex: 3, child: promo),
      ],
    );
  }

  IconData _iconForActivity(String type) {
    switch (type) {
      case 'sale':
        return Icons.shopping_cart_outlined;
      case 'reservation':
        return Icons.calendar_today_outlined;
      case 'purchase':
      case 'receive':
        return Icons.local_shipping_outlined;
      case 'return':
        return Icons.assignment_return_outlined;
      case 'adjustment':
        return Icons.inventory_outlined;
      default:
        return Icons.info_outline;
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
        Icon(icon, size: 17, color: AppColors.electricTeal),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          time,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.business_rounded, color: AppColors.electricTeal),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ملخص المالك — الفروع النشطة: ${asIntOr(ownerData['branches_count'], 1)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.go('/branches'),
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: Text(l10n.branchesTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}