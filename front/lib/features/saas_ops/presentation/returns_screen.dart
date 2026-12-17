import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = context.read<SaasOpsCubit>();
      c.loadCustomerReturns();
      c.loadSupplierReturns();
      c.loadPurchases();
    });
  }

  List<Map<String, dynamic>> _list(SaasOpsState s, String key) {
    final raw = s.section(key);
    return raw is List ? raw.cast<Map<String, dynamic>>() : const [];
  }

  Future<void> _customerReturn() async {
    final saleId = TextEditingController();
    final reason = TextEditingController();
    String refundMethod = 'cash';
    Map<String, dynamic>? sale;
    final qtyControllers = <int, TextEditingController>{};
    final conditions = <int, String>{};
    String? loadError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('مرتجع عميل — من فاتورة بيع'),
          content: SizedBox(
            width: 640,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: formField(
                          saleId,
                          'رقم فاتورة البيع',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
                          final id = int.tryParse(saleId.text.trim());
                          if (id == null) return;
                          try {
                            final loaded = await sl<SaasRepository>()
                                .saleDetail(id);
                            setState(() {
                              sale = loaded;
                              loadError = null;
                              qtyControllers.clear();
                              conditions.clear();
                              for (final item in asList(
                                loaded['items'],
                                (m) => m,
                              )) {
                                final itemId = int.parse('${item['id']}');
                                qtyControllers[itemId] = TextEditingController(
                                  text: '0',
                                );
                                conditions[itemId] = 'sellable';
                              }
                            });
                          } catch (e) {
                            setState(() => loadError = userMessageOf(e));
                          }
                        },
                        child: const Text('بحث'),
                      ),
                    ],
                  ),
                  if (loadError != null)
                    Text(loadError!, style: const TextStyle(color: Colors.red)),
                  if (sale != null) ...[
                    Text(
                      'فاتورة #${sale!['id']} · الإجمالي: ${money(sale!['total'])} · الحالة: ${sale!['status'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...asList(sale!['items'], (m) => m).map((item) {
                      final itemId = int.parse('${item['id']}');
                      final drug = asMap(item['drug']);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                '${drug['name_ar'] ?? item['drug_id']} × ${item['qty']} (مرتجع سابقاً: ${item['returned_qty'] ?? 0})',
                              ),
                            ),
                            Expanded(
                              child: formField(
                                qtyControllers[itemId]!,
                                'الكمية',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: conditions[itemId],
                                decoration: const InputDecoration(
                                  labelText: 'حالة المنتج',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'sellable',
                                    child: Text('صالح للبيع'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'inspect',
                                    child: Text('يحتاج فحصاً'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'damaged',
                                    child: Text('تالف'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    conditions[itemId] = v ?? 'sellable',
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    formField(reason, 'سبب الإرجاع'),
                    DropdownButtonFormField<String>(
                      initialValue: refundMethod,
                      decoration: const InputDecoration(
                        labelText: 'طريقة رد المبلغ',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'cash', child: Text('نقدي')),
                        DropdownMenuItem(value: 'card', child: Text('بطاقة')),
                      ],
                      onChanged: (v) =>
                          setState(() => refundMethod = v ?? refundMethod),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'المنتجات الصالحة فقط تعود للمخزون القابل للبيع؛ الباقي يُحتجز لحين الفحص.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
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
              onPressed: sale == null
                  ? null
                  : () async {
                      final items = <Map<String, dynamic>>[];
                      qtyControllers.forEach((itemId, controller) {
                        final qty = int.tryParse(controller.text) ?? 0;
                        if (qty > 0) {
                          items.add({
                            'sale_item_id': itemId,
                            'qty': qty,
                            'condition': conditions[itemId] ?? 'sellable',
                          });
                        }
                      });
                      if (items.isEmpty) {
                        snack(
                          ctx,
                          'حدد كمية مرتجعة واحدة على الأقل',
                          isError: true,
                        );
                        return;
                      }
                      try {
                        await context.read<SaasOpsCubit>().createCustomerReturn(
                          {
                            'sale_id': int.parse('${sale!['id']}'),
                            'reason': reason.text.trim(),
                            'refund_method': refundMethod,
                            'items': items,
                          },
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          snack(ctx, 'تم تسجيل المرتجع ورد المبلغ');
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          snack(ctx, userMessageOf(e), isError: true);
                        }
                      }
                    },
              child: const Text('اعتماد المرتجع'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _supplierReturn() async {
    final purchases = _list(context.read<SaasOpsCubit>().state, 'purchases');
    int? invoiceId = purchases.isEmpty
        ? null
        : int.parse('${purchases.first['id']}');
    Map<String, dynamic>? invoice;
    final qtyControllers = <int, TextEditingController>{};
    final batchByItem = <int, int>{};
    final reason = TextEditingController();

    Future<void> loadInvoice(
      int id,
      void Function(void Function()) setState,
    ) async {
      final loaded = await sl<SaasRepository>().purchaseDetail(id);
      setState(() {
        invoice = loaded;
        qtyControllers.clear();
        batchByItem.clear();
        for (final item in asList(loaded['items'], (m) => m)) {
          final itemId = int.parse('${item['id']}');
          qtyControllers[itemId] = TextEditingController(text: '0');
          if (item['stock_batch_id'] != null) {
            batchByItem[itemId] = int.parse('${item['stock_batch_id']}');
          }
        }
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('مرتجع مورد — من فاتورة شراء'),
          content: SizedBox(
            width: 640,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (purchases.isEmpty)
                    const Text('لا توجد فواتير شراء')
                  else ...[
                    DropdownButtonFormField<int>(
                      initialValue: invoiceId,
                      decoration: const InputDecoration(
                        labelText: 'فاتورة الشراء',
                        border: OutlineInputBorder(),
                      ),
                      items: purchases
                          .map(
                            (p) => DropdownMenuItem(
                              value: int.parse('${p['id']}'),
                              child: Text(
                                'فاتورة #${p['id']} — ${money(p['total'])}',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) async {
                        invoiceId = v;
                        if (v != null) {
                          try {
                            await loadInvoice(v, setState);
                          } catch (e) {
                            if (ctx.mounted) {
                              snack(ctx, userMessageOf(e), isError: true);
                            }
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    if (invoice != null)
                      ...asList(invoice!['items'], (m) => m).map((item) {
                        final itemId = int.parse('${item['id']}');
                        final drug = asMap(item['drug']);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  '${drug['name_ar'] ?? item['drug_id']} · تشغيلة ${item['batch_no'] ?? ''} · كمية شراء: ${item['qty']}',
                                ),
                              ),
                              Expanded(
                                child: formField(
                                  qtyControllers[itemId]!,
                                  'كمية الإرجاع',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    if (invoice == null)
                      const Text(
                        'اختر فاتورة الشراء لعرض أصنافها.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    formField(reason, 'سبب الإرجاع'),
                  ],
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
              onPressed: invoice == null
                  ? null
                  : () async {
                      final items = <Map<String, dynamic>>[];
                      for (final item in asList(invoice!['items'], (m) => m)) {
                        final itemId = int.parse('${item['id']}');
                        final qty =
                            int.tryParse(qtyControllers[itemId]?.text ?? '') ??
                            0;
                        if (qty > 0 && batchByItem[itemId] != null) {
                          items.add({
                            'drug_id': int.parse('${item['drug_id']}'),
                            'stock_batch_id': batchByItem[itemId],
                            'purchase_item_id': itemId,
                            'qty': qty,
                          });
                        }
                      }
                      if (items.isEmpty) {
                        snack(
                          ctx,
                          'حدد كمية مرتجعة واحدة على الأقل',
                          isError: true,
                        );
                        return;
                      }
                      try {
                        await context.read<SaasOpsCubit>().createSupplierReturn(
                          {
                            'purchase_invoice_id': int.parse(
                              '${invoice!['id']}',
                            ),
                            'reason': reason.text.trim(),
                            'items': items,
                          },
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          snack(ctx, 'تم تسجيل مرتجع المورد وتخفيض المستحق');
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          snack(ctx, userMessageOf(e), isError: true);
                        }
                      }
                    },
              child: const Text('اعتماد المرتجع'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المرتجعات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'مرتجعات العملاء'),
              Tab(text: 'مرتجعات الموردين'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                final c = context.read<SaasOpsCubit>();
                c.loadCustomerReturns();
                c.loadSupplierReturns();
              },
            ),
          ],
        ),
        body: BlocBuilder<SaasOpsCubit, SaasOpsState>(
          builder: (context, state) {
            final customer = _list(state, 'customerReturns');
            final supplier = _list(state, 'supplierReturns');
            return TabBarView(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.icon(
                          onPressed: _customerReturn,
                          icon: const Icon(Icons.assignment_return_outlined),
                          label: const Text('إنشاء مرتجع عميل'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: customer.isEmpty
                          ? const EmptyView(message: 'لا توجد مرتجعات عملاء')
                          : ListView.builder(
                              itemCount: customer.length,
                              itemBuilder: (_, i) {
                                final r = customer[i];
                                return ListTile(
                                  title: Text(
                                    'مرتجع #${r['id']} — فاتورة #${asMap(r['sale'])['id'] ?? r['sale_id']}',
                                  ),
                                  subtitle: Text(
                                    '${r['reason'] ?? ''} · ${r['created_at'] ?? ''}',
                                  ),
                                  trailing: Text(
                                    'رد: ${money(r['refund_amount'])}',
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.icon(
                          onPressed: _supplierReturn,
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: const Text('إنشاء مرتجع مورد'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: supplier.isEmpty
                          ? const EmptyView(message: 'لا توجد مرتجعات موردين')
                          : ListView.builder(
                              itemCount: supplier.length,
                              itemBuilder: (_, i) {
                                final r = supplier[i];
                                return ListTile(
                                  title: Text('مرتجع مورد #${r['id']}'),
                                  subtitle: Text(
                                    '${r['reason'] ?? ''} · ${r['created_at'] ?? ''}',
                                  ),
                                  trailing: Text(
                                    'القيمة: ${money(r['amount'])}',
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
