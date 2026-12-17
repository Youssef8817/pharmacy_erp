import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _central = false;
  final _search = TextEditingController();

  bool get _canManage {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.hasPermission('products');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    context.read<SaasOpsCubit>().loadProducts(
      q: _search.text.trim(),
      central: _central,
    );
  }

  Future<void> _showForm({Map<String, dynamic>? existing}) async {
    final c = <String, TextEditingController>{
      for (final k in [
        'name_ar',
        'name_en',
        'active_ingredient',
        'strength',
        'form',
        'category',
        'manufacturer',
        'unit',
        'price',
        'min_stock',
      ])
        k: TextEditingController(
          text: existing == null ? '' : '${existing[k] ?? ''}',
        ),
    };
    final barcode = TextEditingController(
      text: existing == null
          ? ''
          : ((existing['barcodes'] as List?) ?? []).join(','),
    );
    bool isLocal = existing == null ? true : (existing['is_local'] == true);
    bool isActive = existing?['is_active'] != false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'إضافة منتج' : 'تعديل منتج'),
          content: SizedBox(
            width: 540,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (existing == null)
                    DropdownButtonFormField<String>(
                      initialValue: isLocal ? 'local' : 'central',
                      decoration: const InputDecoration(
                        labelText: 'نوع المنتج',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'local',
                          child: Text('منتج محلي لهذه الصيدلية'),
                        ),
                        DropdownMenuItem(
                          value: 'central',
                          child: Text('دواء في الكتالوج المركزي'),
                        ),
                      ],
                      onChanged: (v) => setState(() => isLocal = v == 'local'),
                    ),
                  const SizedBox(height: 12),
                  formField(c['name_ar']!, 'الاسم العربي', required: true),
                  formField(c['name_en']!, 'الاسم الإنجليزي'),
                  formField(c['active_ingredient']!, 'المادة الفعالة'),
                  formField(c['strength']!, 'التركيز'),
                  formField(
                    c['form']!,
                    'الشكل الصيدلي',
                    hint: 'Tablet / Syrup',
                  ),
                  formField(c['category']!, 'التصنيف'),
                  formField(c['manufacturer']!, 'الشركة المصنعة'),
                  formField(c['unit']!, 'وحدة البيع', hint: 'علبة'),
                  formField(barcode, 'الباركود', hint: 'افصل بينها بفاصلة'),
                  formField(
                    c['price']!,
                    'سعر البيع',
                    required: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  formField(
                    c['min_stock']!,
                    'الحد الأدنى للمخزون',
                    keyboardType: TextInputType.number,
                  ),
                  SwitchListTile(
                    title: const Text('فعال'),
                    value: isActive,
                    onChanged: (v) => setState(() => isActive = v),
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
                final barcodes = barcode.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                final data = <String, dynamic>{
                  'name_ar': c['name_ar']!.text.trim(),
                  'name_en': c['name_en']!.text.trim().isEmpty
                      ? null
                      : c['name_en']!.text.trim(),
                  'active_ingredient': c['active_ingredient']!.text.trim(),
                  'strength': c['strength']!.text.trim(),
                  'form': c['form']!.text.trim(),
                  'category': c['category']!.text.trim(),
                  'manufacturer': c['manufacturer']!.text.trim(),
                  'unit': c['unit']!.text.trim().isEmpty
                      ? 'علبة'
                      : c['unit']!.text.trim(),
                  'price': double.tryParse(c['price']!.text) ?? 0,
                  'min_stock': int.tryParse(c['min_stock']!.text) ?? 5,
                  'barcodes': barcodes,
                  'is_local': isLocal,
                  'is_active': isActive,
                };
                try {
                  final cubit = context.read<SaasOpsCubit>();
                  if (existing == null) {
                    await cubit.createDrug(data);
                  } else {
                    await cubit.updateDrug(
                      int.parse('${existing['id']}'),
                      data,
                    );
                  }
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم الحفظ');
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

  Future<void> _detail(Map<String, dynamic> drug) async {
    final id = int.parse('${drug['id']}');
    await context.read<SaasOpsCubit>().loadDrugDetail(id);
    if (!mounted) return;
    final detail = asMap(
      context.read<SaasOpsCubit>().state.section('drug:$id'),
    );
    final batches = asList(detail['batches'], (m) => m);
    final movements = asList(detail['recent_movements'], (m) => m);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${drug['name_ar'] ?? ''}'),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المادة الفعالة: ${drug['active_ingredient'] ?? ''}'),
                Text(
                  'التركيز: ${drug['strength'] ?? ''} · الشكل: ${drug['form'] ?? ''} · التصنيف: ${drug['category'] ?? ''}',
                ),
                Text(
                  'الشركة: ${drug['manufacturer'] ?? ''} · الوحدة: ${drug['unit'] ?? 'علبة'}',
                ),
                Text('سعر البيع: ${money(drug['price'])}'),
                Text(
                  'المتاح حالياً: ${detail['total_qty'] ?? 0} · قيمة المخزون: ${money(detail['stock_value_at_cost'])}',
                ),
                const Divider(),
                const Text(
                  'التشغيلات (Batches)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (batches.isEmpty)
                  const Text('لا توجد تشغيلات')
                else
                  ...batches.map(
                    (b) => ListTile(
                      dense: true,
                      title: Text(
                        'تشغيلة ${b['batch_no']} — الكمية: ${b['qty']}',
                      ),
                      subtitle: Text(
                        'الصلاحية: ${b['expiry_date'] ?? ''} · التكلفة: ${money(b['unit_cost'])}',
                      ),
                    ),
                  ),
                const Divider(),
                const Text(
                  'سجل الحركة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (movements.isEmpty)
                  const Text('لا توجد حركات')
                else
                  ...movements
                      .take(10)
                      .map(
                        (m) => ListTile(
                          dense: true,
                          title: Text(
                            '${m['type']} — ${m['qty_change'] ?? ''}',
                          ),
                          subtitle: Text('${m['created_at'] ?? ''}'),
                        ),
                      ),
              ],
            ),
          ),
        ),
        actions: [
          if (_canManage) ...[
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _showForm(existing: drug);
              },
              child: const Text('تعديل'),
            ),
            TextButton(
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  'حذف المنتج',
                  'سيتم تعطيل المنتج وإخفاؤه من القوائم.',
                );
                if (!ok || !mounted) return;
                try {
                  await context.read<SaasOpsCubit>().deleteDrug(id);
                  if (mounted) snack(context, 'تم تعطيل المنتج');
                } catch (e) {
                  if (mounted) snack(context, userMessageOf(e), isError: true);
                }
              },
              child: const Text('تعطيل'),
            ),
          ],
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _export() async {
    try {
      final csv = await sl<SaasRepository>().exportCsv('/v1/drugs/export');
      if (mounted) await showCsvDialog(context, 'تصدير المنتجات (CSV)', csv);
    } catch (e) {
      if (mounted) snack(context, userMessageOf(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('products') != c.section('products') ||
          p.section('centralCatalog') != c.section('centralCatalog') ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final raw = state.section(_central ? 'centralCatalog' : 'products');
        final list = raw is List ? raw.cast<Map<String, dynamic>>() : const [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('المنتجات والأدوية'),
            actions: [
              IconButton(
                icon: const Icon(Icons.download_outlined),
                tooltip: 'تصدير CSV',
                onPressed: _canManage ? _export : null,
              ),
              IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
            ],
          ),
          floatingActionButton: _canManage
              ? FloatingActionButton.extended(
                  heroTag: 'products_fab',
                  onPressed: () => _showForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة منتج'),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          hintText: 'بحث بالاسم أو المادة الفعالة أو الباركود…',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _load(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('منتجاتي')),
                        ButtonSegment(
                          value: true,
                          label: Text('الكتالوج المركزي'),
                        ),
                      ],
                      selected: {_central},
                      onSelectionChanged: (s) {
                        setState(() => _central = s.first);
                        _load();
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    state.isLoading(_central ? 'centralCatalog' : 'products') &&
                        list.isEmpty
                    ? const LoadingView()
                    : list.isEmpty
                    ? const EmptyView(message: 'لا توجد منتجات مطابقة')
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final d = list[i];
                          return ListTile(
                            leading: const Icon(Icons.medication_outlined),
                            title: Text(
                              '${d['name_ar'] ?? ''}${d['is_local'] == true ? '  · محلي' : ''}',
                            ),
                            subtitle: Text(
                              [
                                if (d['name_en'] != null) '${d['name_en']}',
                                if (d['active_ingredient'] != null)
                                  '${d['active_ingredient']}',
                                if (d['strength'] != null) '${d['strength']}',
                                if (d['form'] != null) '${d['form']}',
                                if (d['barcodes'] is List)
                                  (d['barcodes'] as List).join(','),
                              ].join(' · '),
                            ),
                            trailing: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  money(d['price']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'متاح: ${d['available_qty'] ?? 0}${d['is_active'] == false ? ' · غير فعال' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => _detail(d),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
