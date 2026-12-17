import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/inventory/inventory_screen.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

class InventoryHubScreen extends StatefulWidget {
  const InventoryHubScreen({super.key});

  @override
  State<InventoryHubScreen> createState() => _InventoryHubScreenState();
}

class _InventoryHubScreenState extends State<InventoryHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final c = context.read<SaasOpsCubit>();
    c.loadStockOverview();
    c.loadStockBatches();
    c.loadStockMovements();
  }

  List<Map<String, dynamic>> _list(SaasOpsState s, String key) {
    final raw = s.section(key);
    return raw is List ? raw.cast<Map<String, dynamic>>() : const [];
  }

  Future<void> _receive() async {
    final fields = <String, TextEditingController>{
      for (final k in [
        'drug_id',
        'batch_no',
        'expiry_date',
        'qty',
        'unit_cost',
        'supplier_id',
      ])
        k: TextEditingController(),
    };
    await _stockDialog(
      title: 'استلام مخزون يدوي',
      fieldKeys: fields.keys.toList(),
      fields: fields,
      submitLabel: 'استلام',
      onSubmit: (values) async {
        await context.read<SaasOpsCubit>().receiveStock({
          'drug_id': int.parse(values['drug_id']!),
          'batch_no': values['batch_no'],
          'expiry_date': values['expiry_date'],
          'qty': int.parse(values['qty']!),
          'unit_cost': double.tryParse(values['unit_cost'] ?? '') ?? 0,
          if ((values['supplier_id'] ?? '').isNotEmpty)
            'supplier_id': int.tryParse(values['supplier_id']!),
        });
      },
    );
  }

  Future<void> _adjust() async {
    final fields = <String, TextEditingController>{
      for (final k in ['drug_id', 'batch_id', 'qty_change', 'reason'])
        k: TextEditingController(),
    };
    await _stockDialog(
      title: 'تسوية مخزون',
      fieldKeys: fields.keys.toList(),
      fields: fields,
      submitLabel: 'تسوية',
      onSubmit: (values) async {
        await context.read<SaasOpsCubit>().adjustStock({
          'drug_id': int.parse(values['drug_id']!),
          'batch_id': int.parse(values['batch_id']!),
          'qty_change': int.parse(values['qty_change']!),
          'reason': values['reason'],
        });
      },
    );
  }

  Future<void> _stockDialog({
    required String title,
    required List<String> fieldKeys,
    required Map<String, TextEditingController> fields,
    required String submitLabel,
    required Future<void> Function(Map<String, String>) onSubmit,
  }) async {
    const labels = {
      'drug_id': 'معرّف المنتج',
      'batch_no': 'رقم التشغيلة',
      'expiry_date': 'تاريخ الصلاحية (YYYY-MM-DD)',
      'qty': 'الكمية',
      'unit_cost': 'تكلفة الوحدة',
      'supplier_id': 'معرّف المورد (اختياري)',
      'batch_id': 'معرّف التشغيلة',
      'qty_change': 'التغيير (+/-)',
      'reason': 'السبب',
    };
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final k in fieldKeys)
                formField(
                  fields[k]!,
                  labels[k] ?? k,
                  keyboardType: k == 'unit_cost'
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : (k == 'expiry_date' || k == 'reason' || k == 'batch_no')
                      ? TextInputType.text
                      : TextInputType.number,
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
                await onSubmit({
                  for (final e in fields.entries) e.key: e.value.text.trim(),
                });
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  snack(ctx, 'تم التنفيذ وتسجيل حركة مخزنية');
                }
              } catch (e) {
                if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
              }
            },
            child: Text(submitLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المخزون'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'نظرة عامة'),
              Tab(text: 'التشغيلات'),
              Tab(text: 'الحركات'),
              Tab(text: 'عمليات'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_shopping_cart_outlined),
              tooltip: 'استلام يدوي',
              onPressed: _receive,
            ),
            IconButton(
              icon: const Icon(Icons.tune_outlined),
              tooltip: 'تسوية',
              onPressed: _adjust,
            ),
            IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          ],
        ),
        body: BlocBuilder<SaasOpsCubit, SaasOpsState>(
          builder: (context, state) {
            final overview = asMap(state.section('stockOverview'));
            final summary = asMap(overview['summary']);
            final products = asList(overview['products'], (m) => m);
            final batches = _list(state, 'stockBatches');
            final movements = _list(state, 'stockMovements');
            return TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _chip('الأصناف', fmtNum(summary['total_products'])),
                        _chip('إجمالي الكميات', fmtNum(summary['total_qty'])),
                        _chip(
                          'القيمة بالتكلفة',
                          money(summary['stock_value_at_cost']),
                        ),
                        _chip('منخفض', fmtNum(summary['low_stock_count'])),
                        _chip('نافد', fmtNum(summary['out_of_stock_count'])),
                        _chip(
                          'قرب الانتهاء 30 يوم',
                          fmtNum(summary['near_expiry_30d_count']),
                        ),
                        _chip('منتهي', fmtNum(summary['expired_count'])),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (products.isEmpty)
                      const EmptyView(message: 'لا توجد أصناف مخزنة بعد')
                    else
                      ...products.map((p) {
                        final drug = asMap(p['drug']);
                        final status = '${p['status'] ?? ''}';
                        return Card(
                          child: ListTile(
                            title: Text('${drug['name_ar'] ?? p['drug_id']}'),
                            subtitle: Text(
                              'متاح: ${p['qty']} · متوسط التكلفة: ${money(p['avg_cost'])} · الأقرب انتهاءً: ${p['nearest_expiry'] ?? '—'}',
                            ),
                            trailing: Chip(
                              label: Text(
                                status == 'out'
                                    ? 'نافد'
                                    : status == 'low'
                                    ? 'منخفض'
                                    : 'متوفر',
                              ),
                              backgroundColor: status == 'in_stock'
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                            ),
                          ),
                        );
                      }),
                  ],
                ),
                batches.isEmpty
                    ? const EmptyView(message: 'لا توجد تشغيلات')
                    : ListView.builder(
                        itemCount: batches.length,
                        itemBuilder: (_, i) {
                          final b = batches[i];
                          final drug = asMap(b['drug']);
                          final supplier = asMap(b['supplier']);
                          return ListTile(
                            title: Text(
                              '${drug['name_ar'] ?? b['drug_id']} — ${b['batch_no']}',
                            ),
                            subtitle: Text(
                              'الكمية المتبقية: ${b['qty']} · الصلاحية: ${b['expiry_date'] ?? ''} · المورد: ${supplier['name'] ?? ''}',
                            ),
                            trailing: Text('تكلفة: ${money(b['unit_cost'])}'),
                          );
                        },
                      ),
                movements.isEmpty
                    ? const EmptyView(message: 'لا توجد حركات مخزنية')
                    : ListView.builder(
                        itemCount: movements.length,
                        itemBuilder: (_, i) {
                          final m = movements[i];
                          final drug = asMap(m['drug']);
                          final user = asMap(m['user']);
                          final change = intOf(m['qty_change']);
                          return ListTile(
                            leading: Icon(
                              change >= 0
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: change >= 0 ? Colors.green : Colors.red,
                              size: 18,
                            ),
                            title: Text(
                              '${drug['name_ar'] ?? m['drug_id']} — ${m['type']}',
                            ),
                            subtitle: Text(
                              '${m['qty_before'] ?? ''} ← ${m['qty_after'] ?? ''} (${m['qty_change']}) · ${m['reason'] ?? m['ref'] ?? ''} · ${user['name'] ?? ''}',
                            ),
                            trailing: Text('${m['created_at'] ?? ''}'),
                          );
                        },
                      ),
                const InventoryScreen(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String label, String value) => Chip(
    label: Text('$label: $value', style: const TextStyle(fontSize: 13)),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
  );
}
