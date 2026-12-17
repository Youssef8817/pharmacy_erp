import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

const _categories = {
  'rent': 'إيجار',
  'utilities': 'كهرباء ومياه',
  'salaries': 'رواتب',
  'maintenance': 'صيانة',
  'operations': 'تشغيل',
  'other': 'أخرى',
};

class FinancialsScreen extends StatefulWidget {
  const FinancialsScreen({super.key});

  @override
  State<FinancialsScreen> createState() => _FinancialsScreenState();
}

class _FinancialsScreenState extends State<FinancialsScreen> {
  String _period = '30d';
  String? _statementType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final c = context.read<SaasOpsCubit>();
    c.loadFinancials(_period);
    c.loadExpenses();
    c.loadCashStatement(_period, _statementType);
  }

  Future<void> _addExpense() async {
    final amount = TextEditingController();
    final desc = TextEditingController();
    String category = 'operations';
    String method = 'cash';
    String date = DateTime.now().toIso8601String().substring(0, 10);
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('تسجيل مصروف'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'نوع المصروف',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.entries
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                formField(
                  amount,
                  'المبلغ',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                formField(desc, 'البيان'),
                TextFormField(
                  readOnly: true,
                  controller: TextEditingController(text: date),
                  decoration: InputDecoration(
                    labelText: 'التاريخ',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () async {
                        final picked = await pickDate(ctx);
                        if (picked != null) setState(() => date = picked);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: const InputDecoration(
                    labelText: 'طريقة الدفع',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'cash',
                      child: Text('نقدي من الخزينة'),
                    ),
                    DropdownMenuItem(
                      value: 'card',
                      child: Text('بطاقة / تحويل'),
                    ),
                  ],
                  onChanged: (v) => setState(() => method = v ?? method),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await context.read<SaasOpsCubit>().createExpense({
                    'category': category,
                    'amount': double.tryParse(amount.text) ?? 0,
                    'description': desc.text.trim(),
                    'payment_method': method,
                    'expense_date': date,
                  });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم تسجيل المصروف');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('financials') != c.section('financials') ||
          p.section('expenses') != c.section('expenses') ||
          p.section('cashStatement') != c.section('cashStatement') ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final summary = asMap(state.section('financials'));
        final expensesRaw = state.section('expenses');
        final expenses = expensesRaw is List
            ? expensesRaw.cast<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[];
        final statementRaw = state.section('cashStatement');
        final statement = statementRaw is List
            ? statementRaw.cast<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[];
        final byCategory = asMap(summary['expenses_by_category']);

        return Scaffold(
          appBar: AppBar(
            title: const Text('الإدارة المالية التشغيلية'),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'financials_fab',
            onPressed: _addExpense,
            icon: const Icon(Icons.add),
            label: const Text('تسجيل مصروف'),
          ),
          body: state.isLoading('financials') && summary.isEmpty
              ? const LoadingView()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PeriodChips(
                      value: _period,
                      onChanged: (v) {
                        setState(() => _period = v);
                        _load();
                      },
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth > 1100
                            ? 3
                            : c.maxWidth > 650
                            ? 2
                            : 1;
                        return GridView.count(
                          crossAxisCount: cols,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 2.8,
                          children: [
                            KpiCard(
                              title: 'إجمالي المبيعات',
                              value: money(summary['total_sales']),
                              icon: Icons.point_of_sale,
                            ),
                            KpiCard(
                              title: 'صافي المبيعات (بعد المرتجعات)',
                              value: money(summary['net_sales']),
                              icon: Icons.receipt_long_outlined,
                            ),
                            KpiCard(
                              title: 'مجمل الربح',
                              value: money(summary['gross_profit']),
                              icon: Icons.trending_up,
                              color: Colors.green,
                              subtitle:
                                  'هامش ${fmtNum(summary['gross_margin_percent'])}%',
                            ),
                            KpiCard(
                              title: 'المصروفات التشغيلية',
                              value: money(summary['expenses']),
                              icon: Icons.money_off_outlined,
                              color: Colors.orange,
                            ),
                            KpiCard(
                              title: 'النتيجة التشغيلية التقديرية',
                              value: money(
                                summary['operating_result_estimate'],
                              ),
                              icon: Icons.account_balance_wallet_outlined,
                              color:
                                  numOf(summary['operating_result_estimate']) <
                                      0
                                  ? Colors.red
                                  : Colors.teal,
                            ),
                            KpiCard(
                              title: 'المستحق للموردين',
                              value: money(summary['suppliers_due']),
                              icon: Icons.local_shipping_outlined,
                              color: Colors.red,
                              subtitle:
                                  'المدفوع خلال الفترة: ${money(summary['paid_to_suppliers'])}',
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${summary['note'] ?? ''}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'المصروفات حسب التصنيف',
                      icon: Icons.category_outlined,
                      child: byCategory.isEmpty
                          ? const EmptyView(
                              message: 'لا توجد مصروفات في الفترة',
                            )
                          : Column(
                              children: byCategory.entries
                                  .map(
                                    (e) => ListTile(
                                      dense: true,
                                      title: Text(_categories[e.key] ?? e.key),
                                      trailing: Text(money(e.value)),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                    SectionCard(
                      title: 'سجل المصروفات',
                      icon: Icons.money_off_outlined,
                      child: expenses.isEmpty
                          ? const EmptyView(message: 'لا توجد مصروفات مسجلة')
                          : Column(
                              children: expenses.map((e) {
                                final user = asMap(e['user']);
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    '${_categories[e['category']] ?? e['category']} — ${money(e['amount'])}',
                                  ),
                                  subtitle: Text(
                                    '${e['description'] ?? ''} · ${e['expense_date'] ?? ''} · ${user['name'] ?? ''}',
                                  ),
                                  trailing: Text(
                                    '${e['payment_method'] ?? ''}',
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    SectionCard(
                      title: 'كشف حساب الخزينة',
                      icon: Icons.account_balance_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String?>(
                            initialValue: _statementType,
                            decoration: const InputDecoration(
                              labelText: 'نوع الحركة',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: null,
                                child: Text('الكل'),
                              ),
                              DropdownMenuItem(
                                value: 'sale',
                                child: Text('مبيعات'),
                              ),
                              DropdownMenuItem(
                                value: 'expense',
                                child: Text('مصروفات'),
                              ),
                              DropdownMenuItem(
                                value: 'supplier_payment',
                                child: Text('مدفوعات موردين'),
                              ),
                              DropdownMenuItem(
                                value: 'sale_return',
                                child: Text('مرتجعات'),
                              ),
                              DropdownMenuItem(
                                value: 'manual_in',
                                child: Text('إيرادات يدوية'),
                              ),
                              DropdownMenuItem(
                                value: 'manual_out',
                                child: Text('صرف يدوي'),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() => _statementType = v);
                              _load();
                            },
                          ),
                          const SizedBox(height: 12),
                          if (statement.isEmpty)
                            const EmptyView(message: 'لا توجد حركات في الفترة')
                          else
                            ...statement.map((m) {
                              final incoming = m['direction'] == 'in';
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  incoming
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: incoming ? Colors.green : Colors.red,
                                  size: 18,
                                ),
                                title: Text(
                                  '${m['type'] ?? ''} — ${money(m['amount'])}',
                                ),
                                subtitle: Text(
                                  '${m['notes'] ?? ''} · ${m['occurred_at'] ?? ''}',
                                ),
                                trailing: Text(
                                  '${m['payment_method'] ?? 'cash'}',
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
