import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';

class ReportsV2Screen extends StatefulWidget {
  const ReportsV2Screen({super.key});

  @override
  State<ReportsV2Screen> createState() => _ReportsV2ScreenState();
}

class _ReportsV2ScreenState extends State<ReportsV2Screen> {
  String _period = '30d';
  int _expiryDays = 90;
  String _status = '';

  void _loadTab(int tab) {
    final cubit = context.read<SaasOpsCubit>();
    switch (tab) {
      case 0:
        cubit.loadReport('sales', period: _period);
      case 1:
        cubit.loadReport('profit', period: _period);
      case 2:
        cubit.loadReport(
          'inventory',
          period: _period,
          status: _status.isEmpty ? null : _status,
        );
      case 3:
        cubit.loadReport('expiry', period: _period, days: _expiryDays);
      case 4:
        cubit.loadReport('purchases', period: _period);
    }
  }

  Future<void> _export(String kind) async {
    try {
      final path = switch (kind) {
        'sales' => '/v1/reports/sales?period=$_period&export=csv',
        'profit' => '/v1/reports/profit?period=$_period&export=csv',
        'inventory' =>
          '/v1/reports/inventory?period=$_period${_status.isEmpty ? '' : '&status=$_status'}&export=csv',
        'expiry' =>
          '/v1/reports/expiry?period=$_period&days=$_expiryDays&export=csv',
        _ => '/v1/reports/purchases?period=$_period&export=csv',
      };
      final csv = await sl<SaasRepository>().exportCsv(path);
      if (mounted) await showCsvDialog(context, 'تصدير التقرير (CSV)', csv);
    } catch (e) {
      if (mounted) snack(context, userMessageOf(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Builder(
        builder: (context) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadTab(0));
          return Scaffold(
            appBar: AppBar(
              title: const Text('التقارير'),
              bottom: TabBar(
                isScrollable: true,
                onTap: _loadTab,
                tabs: const [
                  Tab(text: 'المبيعات'),
                  Tab(text: 'الأرباح'),
                  Tab(text: 'المخزون'),
                  Tab(text: 'الصلاحية'),
                  Tab(text: 'المشتريات'),
                ],
              ),
              actions: [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.download_outlined),
                  tooltip: 'تصدير CSV',
                  onSelected: _export,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'sales',
                      child: Text('تقرير المبيعات'),
                    ),
                    PopupMenuItem(
                      value: 'profit',
                      child: Text('تقرير الأرباح'),
                    ),
                    PopupMenuItem(
                      value: 'inventory',
                      child: Text('تقرير المخزون'),
                    ),
                    PopupMenuItem(
                      value: 'expiry',
                      child: Text('تقرير الصلاحية'),
                    ),
                    PopupMenuItem(
                      value: 'purchases',
                      child: Text('تقرير المشتريات'),
                    ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: PeriodChips(
                      value: _period,
                      onChanged: (v) {
                        setState(() => _period = v);
                        final tab = DefaultTabController.of(context).index;
                        _loadTab(tab);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _salesTab(),
                      _profitTab(),
                      _inventoryTab(),
                      _expiryTab(),
                      _purchasesTab(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _salesTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) => p.section('report:sales') != c.section('report:sales'),
    builder: (context, state) {
      final r = asMap(state.section('report:sales'));
      final byEmployee = asList(r['by_employee'], (m) => m);
      final sales = asList(r['sales'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 24,
            children: [
              Text(
                'الإجمالي: ${money(r['total_sales'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('الفواتير: ${r['invoices_count'] ?? 0}'),
              Text('متوسط الفاتورة: ${money(r['average_invoice'])}'),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'المبيعات حسب الموظف',
            child: byEmployee.isEmpty
                ? const EmptyView()
                : Column(
                    children: byEmployee
                        .map(
                          (e) => ListTile(
                            dense: true,
                            title: Text('${e['cashier_name'] ?? ''}'),
                            subtitle: Text('فواتير: ${e['invoices']}'),
                            trailing: Text(money(e['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
          SectionCard(
            title: 'تفاصيل الفواتير',
            child: sales.isEmpty
                ? const EmptyView()
                : Column(
                    children: sales
                        .map(
                          (s) => ListTile(
                            dense: true,
                            title: Text('فاتورة #${s['id']}'),
                            subtitle: Text(
                              '${s['created_at'] ?? ''} · ${s['payment_method'] ?? ''}',
                            ),
                            trailing: Text(money(s['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    },
  );

  Widget _profitTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:profit') != c.section('report:profit'),
    builder: (context, state) {
      final r = asMap(state.section('report:profit'));
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KpiCard(
            title: 'المبيعات',
            value: money(r['total_sales']),
            icon: Icons.point_of_sale,
          ),
          KpiCard(
            title: 'تكلفة البضاعة المباعة',
            value: money(r['cogs']),
            icon: Icons.inventory_2_outlined,
            color: Colors.orange,
          ),
          KpiCard(
            title: 'مجمل الربح',
            value: money(r['gross_profit']),
            icon: Icons.trending_up,
            color: Colors.green,
            subtitle: 'هامش ${fmtNum(r['gross_margin_percent'])}%',
          ),
          KpiCard(
            title: 'المصروفات التشغيلية',
            value: money(r['expenses']),
            icon: Icons.money_off_outlined,
          ),
          KpiCard(
            title: 'النتيجة التشغيلية التقديرية',
            value: money(r['operating_result_estimate']),
            icon: Icons.account_balance_wallet_outlined,
            color: numOf(r['operating_result_estimate']) < 0
                ? Colors.red
                : Colors.teal,
          ),
          const SizedBox(height: 12),
          Text(
            '${r['note'] ?? ''}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      );
    },
  );

  Widget _inventoryTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:inventory') != c.section('report:inventory'),
    builder: (context, state) {
      final r = asMap(state.section('report:inventory'));
      final rows = asList(r['products'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('الحالة: '),
              DropdownButton<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: '', child: Text('الكل')),
                  DropdownMenuItem(value: 'low', child: Text('منخفض')),
                  DropdownMenuItem(value: 'out', child: Text('نافد')),
                  DropdownMenuItem(value: 'in_stock', child: Text('متوفر')),
                ],
                onChanged: (v) {
                  setState(() => _status = v ?? '');
                  _loadTab(2);
                },
              ),
              const Spacer(),
              Text(
                'قيمة المخزون بالتكلفة: ${money(r['stock_value_at_cost'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const EmptyView(message: 'لا توجد أصناف')
          else
            ...rows.map(
              (p) => ListTile(
                title: Text('${p['name_ar'] ?? ''}'),
                subtitle: Text(
                  'الكمية: ${p['qty']} · الحد الأدنى: ${p['min_stock']} · الحالة: ${p['status']}',
                ),
                trailing: Text(money(p['stock_value'])),
              ),
            ),
        ],
      );
    },
  );

  Widget _expiryTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:expiry') != c.section('report:expiry'),
    builder: (context, state) {
      final r = asMap(state.section('report:expiry'));
      final expired = asList(r['expired'], (m) => m);
      final near = asList(r['near_expiry'], (m) => m);
      Widget batchRow(Map<String, dynamic> b, bool isExpired) {
        final drug = asMap(b['drug']);
        return ListTile(
          leading: Icon(
            isExpired ? Icons.error_outline : Icons.warning_amber,
            color: isExpired ? Colors.red : Colors.orange,
          ),
          title: Text(
            '${drug['name_ar'] ?? b['drug_id']} — تشغيلة ${b['batch_no']}',
          ),
          subtitle: Text('الصلاحية: ${b['expiry_date']} · الكمية: ${b['qty']}'),
          trailing: Text(money(numOf(b['qty']) * numOf(b['unit_cost']))),
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('قرب الانتهاء خلال: '),
              DropdownButton<int>(
                value: _expiryDays,
                items: [30, 60, 90, 180]
                    .map(
                      (d) => DropdownMenuItem(value: d, child: Text('$d يوم')),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _expiryDays = v ?? 90);
                  _loadTab(3);
                },
              ),
            ],
          ),
          SectionCard(
            title: 'منتهية الصلاحية (${expired.length})',
            child: expired.isEmpty
                ? const EmptyView(message: 'لا توجد منتجات منتهية')
                : Column(
                    children: expired.map((b) => batchRow(b, true)).toList(),
                  ),
          ),
          SectionCard(
            title: 'قاربت على الانتهاء (${near.length})',
            child: near.isEmpty
                ? const EmptyView(message: 'لا توجد منتجات قريبة الانتهاء')
                : Column(
                    children: near.map((b) => batchRow(b, false)).toList(),
                  ),
          ),
        ],
      );
    },
  );

  Widget _purchasesTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:purchases') != c.section('report:purchases'),
    builder: (context, state) {
      final r = asMap(state.section('report:purchases'));
      final bySupplier = asList(r['by_supplier'], (m) => m);
      final purchases = asList(r['purchases'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 24,
            children: [
              Text(
                'إجمالي المشتريات: ${money(r['total_purchases'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('المدفوع: ${money(r['total_paid'])}'),
              Text('المتبقي: ${money(r['total_remaining'])}'),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'حسب المورد',
            child: bySupplier.isEmpty
                ? const EmptyView()
                : Column(
                    children: bySupplier
                        .map(
                          (s) => ListTile(
                            dense: true,
                            title: Text('${s['supplier_name'] ?? ''}'),
                            subtitle: Text('المدفوع: ${money(s['paid'])}'),
                            trailing: Text(money(s['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
          SectionCard(
            title: 'الفواتير',
            child: purchases.isEmpty
                ? const EmptyView()
                : Column(
                    children: purchases
                        .map(
                          (p) => ListTile(
                            dense: true,
                            title: Text('فاتورة #${p['id']}'),
                            subtitle: Text(
                              '${p['created_at'] ?? ''} · ${p['status'] ?? ''}',
                            ),
                            trailing: Text(money(p['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    },
  );
}
