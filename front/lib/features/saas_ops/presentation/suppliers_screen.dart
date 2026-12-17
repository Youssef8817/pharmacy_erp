import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SaasOpsCubit>().loadSuppliers(),
    );
  }

  Future<void> _showAdd() async {
    final fields = <String, TextEditingController>{
      for (final k in [
        'name',
        'phone',
        'email',
        'address',
        'tax_id',
        'contact_person',
        'notes',
        'opening_balance',
      ])
        k: TextEditingController(),
    };
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة مورد'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                formField(fields['name']!, 'اسم المورد', required: true),
                formField(fields['phone']!, 'الهاتف'),
                formField(fields['email']!, 'البريد الإلكتروني'),
                formField(fields['address']!, 'العنوان'),
                formField(fields['tax_id']!, 'الرقم الضريبي'),
                formField(fields['contact_person']!, 'شخص التواصل'),
                formField(
                  fields['opening_balance']!,
                  'رصيد افتتاحي مستحق',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                formField(fields['notes']!, 'ملاحظات'),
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
              try {
                await context.read<SaasOpsCubit>().createSupplier({
                  for (final e in fields.entries)
                    if (e.value.text.trim().isNotEmpty)
                      e.key: e.key == 'opening_balance'
                          ? (double.tryParse(e.value.text) ?? 0)
                          : e.value.text.trim(),
                });
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  snack(ctx, 'تمت إضافة المورد');
                }
              } catch (e) {
                if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPay(Map<String, dynamic> supplier) async {
    final amount = TextEditingController();
    final notes = TextEditingController();
    String method = 'cash';
    String date = DateTime.now().toIso8601String().substring(0, 10);
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('سداد مستحق ${supplier['name'] ?? ''}'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('المستحق الحالي: ${money(supplier['balance'])}'),
                const SizedBox(height: 12),
                formField(
                  amount,
                  'المبلغ',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                TextFormField(
                  readOnly: true,
                  controller: TextEditingController(text: date),
                  decoration: InputDecoration(
                    labelText: 'تاريخ الدفع',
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
                    DropdownMenuItem(value: 'cash', child: Text('نقدي')),
                    DropdownMenuItem(value: 'card', child: Text('بطاقة')),
                  ],
                  onChanged: (v) => setState(() => method = v ?? method),
                ),
                const SizedBox(height: 12),
                formField(notes, 'ملاحظات'),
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
                  await context.read<SaasOpsCubit>().createSupplierPayment({
                    'supplier_id': int.parse('${supplier['id']}'),
                    'amount': double.tryParse(amount.text) ?? 0,
                    'payment_date': date,
                    'payment_method': method,
                    if (notes.text.trim().isNotEmpty)
                      'notes': notes.text.trim(),
                  });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم تسجيل الدفعة');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('تسجيل الدفعة'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _detail(Map<String, dynamic> supplier) async {
    final id = int.parse('${supplier['id']}');
    await context.read<SaasOpsCubit>().loadSupplierStatement(id);
    if (!mounted) return;
    final data = asMap(
      context.read<SaasOpsCubit>().state.section('supplierStatement'),
    );
    final statement = asList(data['statement'], (m) => m);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('كشف حساب ${supplier['name'] ?? ''}'),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الرصيد المستحق: ${money(data['balance'])}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Divider(),
                if (statement.isEmpty)
                  const Text('لا توجد حركات')
                else
                  ...statement.map(
                    (e) => ListTile(
                      dense: true,
                      title: Text('${e['label'] ?? ''}'),
                      subtitle: Text('${e['date'] ?? ''}'),
                      trailing: Text(
                        '${numOf(e['amount']) < 0 ? '-' : '+'}${money(e['amount']).replaceAll('-', '')}  · رصيد: ${money(e['running_balance'])}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showPay(supplier);
            },
            child: const Text('تسجيل دفعة'),
          ),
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
          p.section('suppliers') != c.section('suppliers') ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final raw = state.section('suppliers');
        final list = raw is List ? raw.cast<Map<String, dynamic>>() : const [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('الموردون'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<SaasOpsCubit>().loadSuppliers(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'suppliers_fab',
            onPressed: _showAdd,
            icon: const Icon(Icons.add),
            label: const Text('إضافة مورد'),
          ),
          body: state.isLoading('suppliers') && list.isEmpty
              ? const LoadingView()
              : list.isEmpty
              ? const EmptyView(message: 'لا يوجد موردون بعد')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.local_shipping_outlined),
                        title: Text('${s['name'] ?? ''}'),
                        subtitle: Text(
                          '${s['phone'] ?? ''} · إجمالي المشتريات: ${money(s['total_purchases'])} · المدفوع: ${money(s['paid'])}',
                        ),
                        trailing: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'المستحق: ${money(s['balance'])}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: numOf(s['balance']) > 0
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _showPay(s),
                              child: const Text('سداد'),
                            ),
                          ],
                        ),
                        onTap: () => _detail(s),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
