import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<SaasOpsCubit>();
      cubit.loadPurchases();
      cubit.loadSuppliers();
      cubit.loadProducts();
    });
  }

  List<Map<String, dynamic>> _sectionList(SaasOpsState s, String key) {
    final raw = s.section(key);
    return raw is List ? raw.cast<Map<String, dynamic>>() : const [];
  }

  Future<void> _showCreate() async {
    final state = context.read<SaasOpsCubit>().state;
    final suppliers = _sectionList(state, 'suppliers');
    final drugs = _sectionList(state, 'products').isNotEmpty
        ? _sectionList(state, 'products')
        : _sectionList(state, 'centralCatalog');
    int? supplierId = suppliers.isEmpty
        ? null
        : int.parse('${suppliers.first['id']}');
    final invoiceNo = TextEditingController();
    final paid = TextEditingController(text: '0');
    final discount = TextEditingController(text: '0');
    final tax = TextEditingController(text: '0');
    String method = 'cash';
    String date = DateTime.now().toIso8601String().substring(0, 10);
    final rows = [
      _ItemRow(
        drugId: drugs.isEmpty ? null : int.parse('${drugs.first['id']}'),
        qty: TextEditingController(text: '10'),
        cost: TextEditingController(),
        batch: TextEditingController(),
        expiry: TextEditingController(text: date),
      ),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إنشاء فاتورة شراء واستلامها'),
          content: SizedBox(
            width: 680,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (suppliers.isEmpty)
                    const Text(
                      'أضف مورداً أولاً من قسم الموردين (اختياري هنا).',
                    )
                  else
                    DropdownButtonFormField<int>(
                      initialValue: supplierId,
                      decoration: const InputDecoration(
                        labelText: 'المورد',
                        border: OutlineInputBorder(),
                      ),
                      items: suppliers
                          .map(
                            (s) => DropdownMenuItem(
                              value: int.parse('${s['id']}'),
                              child: Text('${s['name'] ?? ''}'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => supplierId = v),
                    ),
                  const SizedBox(height: 12),
                  formField(invoiceNo, 'رقم فاتورة المورد'),
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'تاريخ الفاتورة',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () async {
                          final picked = await pickDate(ctx);
                          if (picked != null) {
                            setState(() => date = picked);
                          }
                        },
                      ),
                    ),
                    controller: TextEditingController(text: date),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'الأصناف المستلمة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...rows.indexed.map((entry) {
                    final row = entry.$2;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<int>(
                              initialValue: row.drugId,
                              decoration: const InputDecoration(
                                labelText: 'المنتج',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: drugs
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: int.parse('${d['id']}'),
                                      child: Text(
                                        '${d['name_ar'] ?? ''}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => row.drugId = v,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: formField(
                              row.qty,
                              'الكمية',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: formField(
                              row.cost,
                              'تكلفة الوحدة',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: formField(row.batch, 'رقم التشغيلة')),
                          const SizedBox(width: 8),
                          Expanded(
                            child: formField(
                              row.expiry,
                              'الصلاحية (YYYY-MM-DD)',
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: rows.length > 1
                                ? () => setState(() => rows.removeAt(entry.$1))
                                : null,
                          ),
                        ],
                      ),
                    );
                  }),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => rows.add(
                          _ItemRow(
                            drugId: drugs.isEmpty
                                ? null
                                : int.parse('${drugs.first['id']}'),
                            qty: TextEditingController(text: '1'),
                            cost: TextEditingController(),
                            batch: TextEditingController(),
                            expiry: TextEditingController(text: date),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة صنف'),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: formField(
                          discount,
                          'الخصم',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: formField(
                          tax,
                          'الضرائب',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: formField(
                          paid,
                          'المدفوع الآن',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: method,
                    decoration: const InputDecoration(
                      labelText: 'طريقة الدفع',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'cash', child: Text('نقدي')),
                      DropdownMenuItem(value: 'card', child: Text('بطاقة')),
                      DropdownMenuItem(
                        value: 'credit',
                        child: Text('آجل (على المورد)'),
                      ),
                    ],
                    onChanged: (v) => setState(() => method = v ?? method),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'عند الاعتماد تُنشأ التشغيلات ويُحدَّث المخزون ويُسجَّل المستحق للمورد.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                final items = <Map<String, dynamic>>[];
                for (final row in rows) {
                  if (row.drugId == null) continue;
                  items.add({
                    'drug_id': row.drugId,
                    'qty': int.tryParse(row.qty.text) ?? 0,
                    'unit_cost': double.tryParse(row.cost.text) ?? 0,
                    'batch_no': row.batch.text.trim().isEmpty
                        ? null
                        : row.batch.text.trim(),
                    'expiry_date': row.expiry.text.trim(),
                  });
                }
                if (items.isEmpty) {
                  snack(ctx, 'أضف صنفاً واحداً على الأقل', isError: true);
                  return;
                }
                try {
                  await context.read<SaasOpsCubit>().createPurchase({
                    'supplier_id': ?supplierId,
                    'invoice_no': invoiceNo.text.trim().isEmpty
                        ? null
                        : invoiceNo.text.trim(),
                    'invoice_date': date,
                    'discount': double.tryParse(discount.text) ?? 0,
                    'tax_amount': double.tryParse(tax.text) ?? 0,
                    'paid_amount': double.tryParse(paid.text) ?? 0,
                    'payment_method': method,
                    'items': items,
                  });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم اعتماد الاستلام وتحديث المخزون');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('اعتماد الاستلام'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _detail(Map<String, dynamic> inv) async {
    final id = int.parse('${inv['id']}');
    await context.read<SaasOpsCubit>().loadPurchaseDetail(id);
    if (!mounted) return;
    final detail = asMap(
      context.read<SaasOpsCubit>().state.section('purchase:$id'),
    );
    final items = asList(detail['items'], (m) => m);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('فاتورة شراء #${detail['id'] ?? id}'),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الإجمالي: ${money(detail['total'])} · المدفوع: ${money(detail['paid_amount'])} · المتبقي: ${money(detail['remaining'])}',
                ),
                Text('الحالة: ${detail['status'] ?? ''}'),
                const Divider(),
                ...items.map((it) {
                  final drug = asMap(it['drug']);
                  return ListTile(
                    dense: true,
                    title: Text('${drug['name_ar'] ?? it['drug_id']}'),
                    subtitle: Text(
                      'الكمية: ${it['qty']} · تكلفة الوحدة: ${money(it['unit_cost'])} · تشغيلة: ${it['batch_no'] ?? ''} · الصلاحية: ${it['expiry_date'] ?? ''}',
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('purchases') != c.section('purchases') ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final list = _sectionList(state, 'purchases');
        return Scaffold(
          appBar: AppBar(
            title: const Text('المشتريات'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<SaasOpsCubit>().loadPurchases(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'purchases_fab',
            onPressed: _showCreate,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('فاتورة شراء جديدة'),
          ),
          body: state.isLoading('purchases') && list.isEmpty
              ? const LoadingView()
              : list.isEmpty
              ? const EmptyView(message: 'لا توجد مشتريات بعد')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final inv = list[i];
                    final supplier = asMap(inv['supplier']);
                    return Card(
                      child: ListTile(
                        title: Text(
                          'فاتورة #${inv['id']}${inv['invoice_no'] != null ? ' · مورد: ${inv['invoice_no']}' : ''}',
                        ),
                        subtitle: Text(
                          '${supplier['name'] ?? ''} · الأصناف: ${inv['items_count'] ?? ''} · المدفوع: ${money(inv['paid_amount'])} · المتبقي: ${money(inv['remaining'])} · ${inv['status'] ?? ''}',
                        ),
                        trailing: Text(
                          money(inv['total']),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _detail(inv),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _ItemRow {
  int? drugId;
  final TextEditingController qty;
  final TextEditingController cost;
  final TextEditingController batch;
  final TextEditingController expiry;
  _ItemRow({
    this.drugId,
    required this.qty,
    required this.cost,
    required this.batch,
    required this.expiry,
  });
}
