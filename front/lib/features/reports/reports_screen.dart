import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/cubit/reports_state.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Reports against the real `/v1/reports/*` endpoints. Each tab loads
/// independently; section data is preserved across loads.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _drugIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsCubit>().loadAll();
    });
  }

  @override
  void dispose() {
    _drugIdController.dispose();
    super.dispose();
  }

  Future<void> _copyToClipboard(String text) async {
    final l10n = AppLocalizations.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.copiedClipboard)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.copyFailed(e))));
      }
    }
  }

  String _sanitizeFilename(String input) {
    return input.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
  }

  String _csvFileName(String type) {
    return '${type}_${DateTime.now().millisecondsSinceEpoch}.csv';
  }

  String _buildSalesCsv(List<Sale> sales) {
    final buffer = StringBuffer();
    buffer.writeln(
      'رقم الفاتورة,التاريخ,الكاشير,عدد الأصناف,الإجمالي,طريقة الدفع,الحالة',
    );
    for (final sale in sales) {
      buffer.writeln(
        '#${sale.id},${sale.createdAt ?? ''},${sale.cashierName},'
        '${sale.itemsCount ?? 0},${sale.total.toStringAsFixed(2)},'
        '${sale.paymentMethod},${sale.status}',
      );
    }
    return buffer.toString();
  }

  String _buildLowStockCsv(List<dynamic> items) {
    final buffer = StringBuffer();
    buffer.writeln('معرف الدواء,الاسم,المخزون الحالي,الحد الأدنى,الحالة');
    for (final item in items) {
      buffer.writeln(
        '${item.drugId},${item.nameAr ?? ''},${item.totalQty},${item.minQty ?? 0},${item.totalQty <= (item.minQty ?? 0) ? 'منخفض' : 'طبيعي'}',
      );
    }
    return buffer.toString();
  }

  String _buildNearExpiryCsv(List<dynamic> batches) {
    final buffer = StringBuffer();
    buffer.writeln(
      'معرف الدواء,التشغيلة,تاريخ الانتهاء,الكمية,الأيام المتبقية,الحالة',
    );
    for (final batch in batches) {
      final expiryDate = batch.expiryDate != null
          ? DateTime.tryParse(batch.expiryDate!)
          : null;
      final daysLeft = expiryDate != null
          ? expiryDate.difference(DateTime.now()).inDays
          : 0;
      final status = daysLeft < 0
          ? 'منتهية'
          : (daysLeft <= 30 ? 'قريبة' : 'آمنة');
      buffer.writeln(
        '${batch.drugId},${batch.batchNo},${batch.expiryDate ?? ''},${batch.qty},$daysLeft,$status',
      );
    }
    return buffer.toString();
  }

  String _buildTopSellingCsv(List<dynamic> items) {
    final buffer = StringBuffer();
    buffer.writeln('معرف الدواء,الاسم,إجمالي الكمية المباعة,عدد الفواتير');
    for (final item in items) {
      buffer.writeln(
        '${item.drugId},${item.nameAr ?? ''},${item.totalQty},${item.salesCount ?? 0}',
      );
    }
    return buffer.toString();
  }

  String _buildMovementsCsv(List<dynamic> movements) {
    final buffer = StringBuffer();
    buffer.writeln('النوع,التاريخ,تغيير الكمية,المرجع,المستخدم');
    for (final m in movements) {
      buffer.writeln(
        '${m.type},${m.createdAt ?? ''},${m.qtyChange},${m.reference ?? ''},${m.userName ?? ''}',
      );
    }
    return buffer.toString();
  }

  Future<void> _exportSalesCsv(List<Sale> sales, String type) async {
    await _copyToClipboard(_buildSalesCsv(sales));
  }

  Future<void> _copySalesCsv(List<Sale> sales) async {
    await _copyToClipboard(_buildSalesCsv(sales));
  }

  Widget _buildSalesList(
    BuildContext context,
    List<Sale> sales,
    AppLocalizations l10n,
    String exportType,
  ) {
    if (sales.isEmpty) {
      return EmptyState.noData(
        title: 'لا توجد مبيعات',
        message: 'لم يتم العثور على مبيعات في الفترة المحددة',
      );
    }
    final revenue = sales.fold(0.0, (sum, s) => sum + s.total);

    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        _ReportSummaryCard(
          title: l10n.totalSalesCount,
          value: '${sales.length}',
          subtitle: 'إجمالي الفواتير',
          icon: LucideIcons.receipt,
          iconColor: AppColors.electricTeal,
        ),
        SizedBox(height: DesignTokens.space3),
        _ReportSummaryCard(
          title: l10n.revenue,
          value: revenue.toStringAsFixed(2),
          subtitle: 'إجمالي الإيرادات',
          icon: LucideIcons.dollarSign,
          iconColor: AppColors.successGreen,
        ),
        SizedBox(height: DesignTokens.space4),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _exportSalesCsv(sales, exportType),
                icon: Icon(LucideIcons.download, size: DesignTokens.iconSm),
                label: Text('تصدير CSV'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: DesignTokens.space2),
                ),
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _copySalesCsv(sales),
                icon: Icon(LucideIcons.copy, size: DesignTokens.iconSm),
                label: Text(l10n.copyCsv),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: DesignTokens.space2),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.space2),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go('/invoices'),
            icon: Icon(LucideIcons.receipt, size: DesignTokens.iconSm),
            label: Text(l10n.invoicesTitle),
          ),
        ),
        SizedBox(height: DesignTokens.space4),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(LucideIcons.list, color: AppColors.electricTeal),
                title: Text(
                  'تفاصيل المبيعات',
                  style: TextStyle(fontWeight: DesignTokens.weightBold),
                ),
                subtitle: Text('${sales.length} فاتورة'),
              ),
              Divider(height: 1),
              ...sales.map((sale) => _SaleListTile(sale: sale)).toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLowStockList(
    BuildContext context,
    List<dynamic> items,
    AppLocalizations l10n,
  ) {
    if (items.isEmpty) {
      return EmptyState.noData(
        title: l10n.noLowStock,
        message: 'جميع المنتجات تتوفر بكميات كافية',
      );
    }
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copyToClipboard(_buildLowStockCsv(items)),
                icon: Icon(LucideIcons.download, size: DesignTokens.iconSm),
                label: Text('تصدير CSV'),
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _copyToClipboard(_buildLowStockCsv(items)),
                icon: Icon(LucideIcons.copy, size: DesignTokens.iconSm),
                label: Text(l10n.copyCsv),
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.space3),
        Card(
          child: Column(
            children: items.map((item) => _LowStockTile(item: item)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNearExpiryList(
    BuildContext context,
    List<dynamic> batches,
    AppLocalizations l10n,
  ) {
    if (batches.isEmpty) {
      return EmptyState.noData(
        title: 'لا توجد منتجات قريبة من الانتهاء',
        message: 'جميع التشغيلات لها صلاحية كافية',
      );
    }
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copyToClipboard(_buildNearExpiryCsv(batches)),
                icon: Icon(LucideIcons.download, size: DesignTokens.iconSm),
                label: Text('تصدير CSV'),
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _copyToClipboard(_buildNearExpiryCsv(batches)),
                icon: Icon(LucideIcons.copy, size: DesignTokens.iconSm),
                label: Text(l10n.copyCsv),
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.space3),
        Card(
          child: Column(
            children: batches
                .map((batch) => _NearExpiryTile(batch: batch))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTopSellingList(
    BuildContext context,
    List<dynamic> items,
    AppLocalizations l10n,
  ) {
    if (items.isEmpty) {
      return EmptyState.noData(
        title: 'لا توجد بيانات',
        message: 'لا توجد مبيعات في الفترة المحددة',
      );
    }
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copyToClipboard(_buildTopSellingCsv(items)),
                icon: Icon(LucideIcons.download, size: DesignTokens.iconSm),
                label: Text('تصدير CSV'),
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _copyToClipboard(_buildTopSellingCsv(items)),
                icon: Icon(LucideIcons.copy, size: DesignTokens.iconSm),
                label: Text(l10n.copyCsv),
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.space3),
        Card(
          child: Column(
            children: items.map((item) => _TopSellingTile(item: item)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildItemMovementTab(
    BuildContext context,
    ReportsState state,
    AppLocalizations l10n,
  ) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(DesignTokens.screenPadding),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _drugIdController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.drugId,
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: DesignTokens.iconMd,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        DesignTokens.inputRadius,
                      ),
                    ),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(width: DesignTokens.space3),
              FilledButton.icon(
                onPressed: () {
                  final id = int.tryParse(_drugIdController.text.trim());
                  if (id != null) {
                    context.read<ReportsCubit>().loadItemMovement(id);
                  }
                },
                icon: Icon(LucideIcons.refreshCw, size: DesignTokens.iconSm),
                label: Text(l10n.loadReport),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: DesignTokens.space4,
                    vertical: DesignTokens.space2,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildMovementsList(context, state, l10n)),
      ],
    );
  }

  Widget _buildMovementsList(
    BuildContext context,
    ReportsState state,
    AppLocalizations l10n,
  ) {
    if (state.movements.isEmpty) {
      return EmptyState.noData(
        title: 'لا توجد حركات',
        message: l10n.enterItemIdLoad,
      );
    }
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _copyToClipboard(_buildMovementsCsv(state.movements)),
                icon: Icon(LucideIcons.download, size: DesignTokens.iconSm),
                label: Text('تصدير CSV'),
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            Expanded(
              child: FilledButton.icon(
                onPressed: () =>
                    _copyToClipboard(_buildMovementsCsv(state.movements)),
                icon: Icon(LucideIcons.copy, size: DesignTokens.iconSm),
                label: Text(l10n.copyCsv),
              ),
            ),
          ],
        ),
        SizedBox(height: DesignTokens.space3),
        Card(
          child: Column(
            children: state.movements
                .map((m) => _MovementTile(movement: m))
                .toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile =
        MediaQuery.sizeOf(context).width < DesignTokens.breakpointTablet;
    final tabs = [
      ('sales_today', LucideIcons.shoppingCart, l10n.salesToday),
      ('sales_month', LucideIcons.calendar, l10n.salesThisMonth),
      ('low_stock', LucideIcons.alertTriangle, l10n.lowStockTitle),
      ('near_expiry', LucideIcons.clock, l10n.nearExpiryTitle),
      ('top_selling', LucideIcons.trendingUp, l10n.topSellingTitle),
      ('item_movement', LucideIcons.activity, l10n.itemMovementTitle),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reportsTitle),
          actions: [
            IconButton(
              icon: Icon(LucideIcons.refreshCw, size: DesignTokens.iconMd),
              tooltip: l10n.refresh,
              onPressed: () => context.read<ReportsCubit>().loadAll(),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(isMobile ? 56 : 48),
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: TextStyle(
                  fontWeight: DesignTokens.weightSemiBold,
                  fontSize: 12,
                ),
                unselectedLabelStyle: TextStyle(
                  fontWeight: DesignTokens.weightMedium,
                  fontSize: 12,
                ),
                tabs: tabs.map((tab) {
                  return Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tab.$2, size: 16),
                        SizedBox(width: 6),
                        Text(tab.$3),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        body: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (context, state) {
            if (state.isLoading &&
                state.salesToday.isEmpty &&
                state.salesMonth.isEmpty &&
                state.lowStock.isEmpty &&
                state.nearExpiry.isEmpty &&
                state.topSelling.isEmpty) {
              return _buildLoadingSkeleton();
            }
            return TabBarView(
              children: [
                _buildSalesList(context, state.salesToday, l10n, 'today'),
                _buildSalesList(context, state.salesMonth, l10n, 'month'),
                _buildLowStockList(context, state.lowStock, l10n),
                _buildNearExpiryList(context, state.nearExpiry, l10n),
                _buildTopSellingList(context, state.topSelling, l10n),
                _buildItemMovementTab(context, state, l10n),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        SkeletonKpiCard(),
        SizedBox(height: DesignTokens.space3),
        SkeletonKpiCard(),
        SizedBox(height: DesignTokens.space4),
        SkeletonCard(hasImage: false, hasAction: true, subtitleLines: 0),
        SizedBox(height: DesignTokens.space3),
        SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 5),
      ],
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const _ReportSummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(DesignTokens.space3),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              child: Icon(icon, size: DesignTokens.iconXl, color: iconColor),
            ),
            SizedBox(width: DesignTokens.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: DesignTokens.weightSemiBold,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: DesignTokens.space1),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: DesignTokens.weightExtraBold,
                      fontFamily: DesignTokens.fontFamilyMono,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: DesignTokens.space1),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaleListTile extends StatelessWidget {
  final Sale sale;

  const _SaleListTile({required this.sale});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      isThreeLine: true,
      minVerticalPadding: DesignTokens.space2,
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      onTap: () => context.go('/invoices/${sale.id}'),
      leading: CircleAvatar(
        backgroundColor: AppColors.electricTeal.withValues(alpha: 0.1),
        child: Icon(
          LucideIcons.receipt,
          size: DesignTokens.iconSm,
          color: AppColors.electricTeal,
        ),
      ),
      title: Text(
        '#${sale.id}',
        style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
      ),
      subtitle: Text(
        '${sale.createdAt ?? ''} · ${sale.cashierName}',
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            sale.total.toStringAsFixed(2),
            style: TextStyle(
              fontWeight: DesignTokens.weightExtraBold,
              fontFamily: DesignTokens.fontFamilyMono,
              color: AppColors.electricTeal,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: DesignTokens.space1),
            padding: EdgeInsets.symmetric(
              horizontal: DesignTokens.space2,
              vertical: DesignTokens.space1,
            ),
            decoration: BoxDecoration(
              color: AppColors.electricTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
            ),
            child: Text(
              sale.paymentMethod,
              style: TextStyle(
                fontSize: 10,
                fontWeight: DesignTokens.weightMedium,
                color: AppColors.electricTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LowStockTile extends StatelessWidget {
  final dynamic item;

  const _LowStockTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLow = item.totalQty <= (item.minQty ?? 0);

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      leading: Container(
        padding: EdgeInsets.all(DesignTokens.space2),
        decoration: BoxDecoration(
          color: isLow
              ? AppColors.warningAmber.withValues(alpha: 0.1)
              : AppColors.successGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        child: Icon(
          isLow ? LucideIcons.alertTriangle : LucideIcons.checkCircle2,
          color: isLow ? AppColors.warningAmber : AppColors.successGreen,
          size: DesignTokens.iconMd,
        ),
      ),
      title: Text(
        item.nameAr ?? 'دواء #${item.drugId}',
        style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
      ),
      subtitle: Text(
        'الحد الأدنى: ${item.minQty ?? 0}',
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${item.totalQty}',
            style: TextStyle(
              fontWeight: DesignTokens.weightExtraBold,
              fontSize: 18,
              fontFamily: DesignTokens.fontFamilyMono,
              color: isLow ? AppColors.warningAmber : AppColors.successGreen,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: DesignTokens.space1),
            padding: EdgeInsets.symmetric(
              horizontal: DesignTokens.space2,
              vertical: DesignTokens.space1,
            ),
            decoration: BoxDecoration(
              color: isLow
                  ? AppColors.warningAmber.withValues(alpha: 0.1)
                  : AppColors.successGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
            ),
            child: Text(
              isLow ? 'منخفض' : 'طبيعي',
              style: TextStyle(
                fontSize: 10,
                fontWeight: DesignTokens.weightSemiBold,
                color: isLow ? AppColors.warningAmber : AppColors.successGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearExpiryTile extends StatelessWidget {
  final dynamic batch;

  const _NearExpiryTile({required this.batch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expiryDate = batch.expiryDate != null
        ? DateTime.tryParse(batch.expiryDate!)
        : null;
    final daysLeft = expiryDate != null
        ? expiryDate.difference(DateTime.now()).inDays
        : 0;
    final isExpired = daysLeft < 0;
    final isCritical = daysLeft <= 30 && !isExpired;

    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    if (isExpired) {
      statusColor = AppColors.errorCoral;
      statusIcon = LucideIcons.alertCircle;
      statusLabel = l10n.nearExpiryExpired;
    } else if (isCritical) {
      statusColor = AppColors.warningAmber;
      statusIcon = LucideIcons.clock;
      statusLabel = l10n.nearExpiryCritical(daysLeft);
    } else {
      statusColor = AppColors.successGreen;
      statusIcon = LucideIcons.checkCircle2;
      statusLabel = l10n.nearExpirySafe(daysLeft);
    }

    final leading = Container(
      padding: EdgeInsets.all(DesignTokens.space2),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
      ),
      child: Icon(statusIcon, color: statusColor, size: DesignTokens.iconMd),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.batchDrugTitle(batch.batchNo, batch.drugId),
          style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
        ),
        SizedBox(height: DesignTokens.space1),
        Text(
          l10n.batchExpirySubtitle(
            batch.expiryDate ?? l10n.notSpecified,
            batch.qty,
          ),
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
    final trailing = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${batch.qty}',
          style: TextStyle(
            fontWeight: DesignTokens.weightExtraBold,
            fontSize: 18,
            fontFamily: DesignTokens.fontFamilyMono,
          ),
        ),
        Container(
          margin: EdgeInsets.only(top: DesignTokens.space1),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space2,
            vertical: DesignTokens.space1,
          ),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
          ),
          child: Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: DesignTokens.weightSemiBold,
              color: statusColor,
            ),
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leading,
          SizedBox(width: DesignTokens.space3),
          Expanded(child: details),
          SizedBox(width: DesignTokens.space2),
          SizedBox(width: 72, child: trailing),
        ],
      ),
    );
  }
}

class _TopSellingTile extends StatelessWidget {
  final dynamic item;

  const _TopSellingTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      leading: CircleAvatar(
        backgroundColor: AppColors.electricTeal.withValues(alpha: 0.1),
        child: Icon(
          LucideIcons.trendingUp,
          size: DesignTokens.iconSm,
          color: AppColors.electricTeal,
        ),
      ),
      title: Text(
        item.nameAr ?? 'دواء #${item.drugId}',
        style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
      ),
      subtitle: Text(
        'عدد الفواتير: ${item.salesCount ?? 0}',
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
      trailing: Text(
        '${item.totalQty}',
        style: TextStyle(
          fontWeight: DesignTokens.weightExtraBold,
          fontSize: 18,
          fontFamily: DesignTokens.fontFamilyMono,
          color: AppColors.electricTeal,
        ),
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  final dynamic movement;

  const _MovementTile({required this.movement});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    IconData typeIcon;
    Color typeColor;
    switch (movement.type) {
      case 'sale':
        typeIcon = LucideIcons.shoppingCart;
        typeColor = AppColors.electricTeal;
        break;
      case 'purchase':
      case 'receive':
        typeIcon = LucideIcons.truck;
        typeColor = AppColors.successGreen;
        break;
      case 'return':
        typeIcon = LucideIcons.rotateCcw;
        typeColor = AppColors.warningAmber;
        break;
      case 'adjustment':
        typeIcon = LucideIcons.minusCircle;
        typeColor = AppColors.errorCoral;
        break;
      default:
        typeIcon = LucideIcons.info;
        typeColor = AppColors.textSecondary;
    }

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      leading: Container(
        padding: EdgeInsets.all(DesignTokens.space2),
        decoration: BoxDecoration(
          color: typeColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        child: Icon(typeIcon, color: typeColor, size: DesignTokens.iconMd),
      ),
      title: Text(
        movement.type.toString().toUpperCase(),
        style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
      ),
      subtitle: Text(
        '${movement.createdAt ?? ''} · ${movement.reference ?? ''}',
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${movement.qtyChange > 0 ? '+' : ''}${movement.qtyChange}',
            style: TextStyle(
              fontWeight: DesignTokens.weightExtraBold,
              fontSize: 16,
              fontFamily: DesignTokens.fontFamilyMono,
              color: movement.qtyChange > 0
                  ? AppColors.successGreen
                  : AppColors.errorCoral,
            ),
          ),
          if (movement.userName != null)
            Text(
              movement.userName,
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
