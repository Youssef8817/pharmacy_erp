import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/core/widgets/searchable_picker.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
        'wholesale_price',
        'tax_rate',
        'min_stock',
        'image_url',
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
    bool isRx = existing?['is_rx'] == true;

    // Alternative units
    final altUnits = <Map<String, dynamic>>[];
    if (existing != null && existing['alternative_units'] is List) {
      altUnits.addAll((existing['alternative_units'] as List).cast<Map<String, dynamic>>());
    }

    // Alternatives/equivalents
    final alternatives = <int>[];
    if (existing != null && existing['alternative_ids'] is List) {
      alternatives.addAll((existing['alternative_ids'] as List).cast<int>());
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'إضافة منتج' : 'تعديل منتج'),
          content: SizedBox(
            width: 700,
            child: SingleChildScrollView(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 48,
                      child: TabBar(
                        tabs: const [
                          Tab(text: 'أساسي', icon: Icon(Icons.info_outline)),
                          Tab(text: 'وحدات وبدائل', icon: Icon(Icons.swap_horiz)),
                          Tab(text: 'تسعير وضريبة', icon: Icon(Icons.attach_money)),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 500,
                      child: TabBarView(
                        children: [
                          // Basic Info Tab
                          SingleChildScrollView(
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
                                _buildImageField(c['image_url']!, setState),
                                const SizedBox(height: 12),
                                formField(c['name_ar']!, 'الاسم العربي', required: true),
                                formField(c['name_en']!, 'الاسم الإنجليزي'),
                                formField(c['active_ingredient']!, 'المادة الفعالة'),
                                formField(c['strength']!, 'التركيز'),
                                formField(
                                  c['form']!,
                                  'الشكل الصيدلي',
                                  hint: 'Tablet / Syrup / Injection',
                                ),
                                formField(c['category']!, 'التصنيف'),
                                formField(c['manufacturer']!, 'الشركة المصنعة'),
                                formField(c['unit']!, 'وحدة البيع الأساسية', hint: 'علبة'),
                                formField(barcode, 'الباركود', hint: 'افصل بينها بفاصلة'),
                                const SizedBox(height: 8),
                                SwitchListTile(
                                  title: const Text('منتج طبي (يحتاج روشتة)'),
                                  value: isRx,
                                  onChanged: (v) => setState(() => isRx = v),
                                  dense: true,
                                ),
                                SwitchListTile(
                                  title: const Text('فعال'),
                                  value: isActive,
                                  onChanged: (v) => setState(() => isActive = v),
                                  dense: true,
                                ),
                              ],
                            ),
                          ),
                          // Alternative Units Tab
                          SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    'وحدات بديلة (مثال: علبة = 10 شرائط = 100 قرص)',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                ...altUnits.asMap().entries.map((entry) {
                                  final idx = entry.key;
                                  final u = entry.value;
                                  final nameCtrl = TextEditingController(text: u['name'] ?? '');
                                  final factorCtrl = TextEditingController(text: '${u['conversion_factor'] ?? 1}');
                                  final barcodeCtrl = TextEditingController(text: u['barcode'] ?? '');
                                  return Card(
                                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: formField(nameCtrl, 'اسم الوحدة', hint: 'شريط، قرص، أمبول...'),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            flex: 2,
                                            child: formField(
                                              factorCtrl,
                                              'معامل التحويل',
                                              hint: '10',
                                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            flex: 2,
                                            child: formField(barcodeCtrl, 'باركود الوحدة'),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                                            onPressed: () => setState(() => altUnits.removeAt(idx)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.add),
                                    label: const Text('إضافة وحدة بديلة'),
                                    onPressed: () => setState(() => altUnits.add({
                                      'name': '',
                                      'conversion_factor': 1,
                                      'barcode': '',
                                    })),
                                  ),
                                ),
                                const Divider(),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    'منتجات بديلة/مماثلة (Equivalents)',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                DrugSearchablePicker(
                                  label: 'إضافة بديل',
                                  hint: 'ابحث عن منتج لإضافته كبديل',
                                  onChanged: (drug) {
                                    if (drug != null && !alternatives.contains(drug.id)) {
                                      setState(() => alternatives.add(drug.id));
                                    }
                                  },
                                  validator: null,
                                  enabled: true,
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: alternatives.map((altId) {
                                    final altDrug = existing != null 
                                        ? (existing['alternatives'] as List?)?.firstWhere(
                                            (a) => a['id'] == altId,
                                            orElse: () => {'name_ar': 'منتج #$altId'},
                                          )
                                        : {'name_ar': 'منتج #$altId'};
                                    return Chip(
                                      label: Text('${altDrug['name_ar']}'),
                                      deleteIcon: const Icon(Icons.close, size: 16),
                                      onDeleted: () => setState(() => alternatives.remove(altId)),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          // Pricing & Tax Tab
                          SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                formField(
                                  c['price']!,
                                  'سعر البيع (تجزئة)',
                                  required: true,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                ),
                                formField(
                                  c['wholesale_price']!,
                                  'سعر الجملة',
                                  hint: 'اختياري - للبيع بكميات',
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                ),
                                formField(
                                  c['tax_rate']!,
                                  'نسبة الضريبة (%)',
                                  hint: 'مثال: 14 للضريبة 14%',
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'قواعد التسعير المتقدمة',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                _buildPricingRules(existing, setState),
                                const SizedBox(height: 16),
                                formField(
                                  c['min_stock']!,
                                  'الحد الأدنى للمخزون',
                                  keyboardType: TextInputType.number,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
                  'wholesale_price': c['wholesale_price']!.text.trim().isEmpty
                      ? null
                      : double.tryParse(c['wholesale_price']!.text),
                  'tax_rate': c['tax_rate']!.text.trim().isEmpty
                      ? null
                      : double.tryParse(c['tax_rate']!.text),
                  'min_stock': int.tryParse(c['min_stock']!.text) ?? 5,
                  'barcodes': barcodes,
                  'is_local': isLocal,
                  'is_active': isActive,
                  'is_rx': isRx,
                  'image_url': c['image_url']!.text.trim().isEmpty
                      ? null
                      : c['image_url']!.text.trim(),
                  'alternative_units': altUnits.map((u) => {
                    'name': u['name'] ?? '',
                    'conversion_factor': double.tryParse('${u['conversion_factor']}') ?? 1,
                    'barcode': u['barcode'] ?? '',
                  }).where((u) => u['name'].toString().isNotEmpty).toList(),
                  'alternative_ids': alternatives,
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

  Widget _buildImageField(TextEditingController controller, StateSetter setState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'رابط الصورة (URL)',
            hintText: 'https://example.com/image.jpg',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.image_search),
              onPressed: () async {
                // Could open image picker or camera here
                snack(context, 'يمكنك لصق رابط صورة أو تكامل مع تخزين سحابي لاحقاً');
              },
            ),
          ),
        ),
        if (controller.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            child: Image.network(
              controller.text,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                color: Colors.grey[200],
                child: const Center(child: Icon(Icons.broken_image, size: 48)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPricingRules(Map<String, dynamic>? existing, StateSetter setState) {
    // Placeholder for advanced pricing rules (volume discounts, customer tiers, etc.)
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.info, size: 16, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'قواعد التسعير المتقدمة (خصومات كمية، شرائح عملاء، إلخ) ستضاف في إصدار قادم',
                style: TextStyle(fontSize: 12, color: Colors.blue[700]),
              ),
            ],
          ),
        ],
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
    final altUnits = drug['alternative_units'] is List ? (drug['alternative_units'] as List).cast<Map<String, dynamic>>() : <Map<String, dynamic>>[];
    final alternatives = drug['alternatives'] is List ? (drug['alternatives'] as List).cast<Map<String, dynamic>>() : <Map<String, dynamic>>[];
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${drug['name_ar'] ?? ''}'),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(
            child: DefaultTabController(
              length: 3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 48,
                    child: TabBar(
                      tabs: const [
                        Tab(text: 'تفاصيل', icon: Icon(Icons.info_outline)),
                        Tab(text: 'وحدات وبدائل', icon: Icon(Icons.swap_horiz)),
                        Tab(text: 'تشغيلات وحركة', icon: Icon(Icons.history)),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 500,
                    child: TabBarView(
                      children: [
                        // Details Tab
                        SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (drug['image_url'] != null && drug['image_url'].toString().isNotEmpty) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                                  child: Image.network(
                                    drug['image_url'],
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 200,
                                      color: Colors.grey[200],
                                      child: const Center(child: Icon(Icons.broken_image, size: 48)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              _detailRow('الاسم العربي', drug['name_ar'] ?? ''),
                              _detailRow('الاسم الإنجليزي', drug['name_en'] ?? '—'),
                              _detailRow('المادة الفعالة', drug['active_ingredient'] ?? ''),
                              _detailRow('التركيز', drug['strength'] ?? ''),
                              _detailRow('الشكل الصيدلي', drug['form'] ?? ''),
                              _detailRow('التصنيف', drug['category'] ?? ''),
                              _detailRow('الشركة المصنعة', drug['manufacturer'] ?? ''),
                              _detailRow('وحدة البيع', drug['unit'] ?? 'علبة'),
                              _detailRow('الباركود', (drug['barcodes'] as List?)?.join(', ') ?? '—'),
                              _detailRow('سعر التجزئة', money(drug['price'])),
                              _detailRow('سعر الجملة', drug['wholesale_price'] != null ? money(drug['wholesale_price']) : '—'),
                              _detailRow('نسبة الضريبة', drug['tax_rate'] != null ? '${drug['tax_rate']}%' : '—'),
                              _detailRow('الحد الأدنى للمخزون', '${drug['min_stock'] ?? 5}'),
                              _detailRow('منتج طبي (روشتة)', drug['is_rx'] == true ? 'نعم' : 'لا'),
                              _detailRow('الحالة', drug['is_active'] == false ? 'غير فعال' : 'فعال'),
                              _detailRow('النوع', drug['is_local'] == true ? 'محلي' : 'مركزي'),
                              _detailRow('المتاح حالياً', '${detail['total_qty'] ?? 0}'),
                              _detailRow('قيمة المخزون (تكلفة)', money(detail['stock_value_at_cost'])),
                            ],
                          ),
                        ),
                        // Units & Alternatives Tab
                        SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (altUnits.isNotEmpty) ...[
                                const Text('وحدات بديلة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 8),
                                ...altUnits.map((u) => Card(
                                  child: ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.straighten),
                                    title: Text(u['name'] ?? ''),
                                    subtitle: Text('معامل التحويل: ${u['conversion_factor']} · باركود: ${u['barcode'] ?? '—'}'),
                                  ),
                                )),
                                const Divider(),
                              ] else
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('لا توجد وحدات بديلة', style: TextStyle(color: Colors.grey)),
                                ),
                              if (alternatives.isNotEmpty) ...[
                                const Text('منتجات بديلة/مماثلة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 8),
                                ...alternatives.map((a) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.swap_horiz),
                                  title: Text(a['name_ar'] ?? 'منتج #${a['id']}'),
                                  subtitle: Text('${a['strength'] ?? ''} · ${a['form'] ?? ''}'),
                                  trailing: Text(money(a['price'])),
                                )),
                              ] else
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('لا توجد منتجات بديلة', style: TextStyle(color: Colors.grey)),
                                ),
                            ],
                          ),
                        ),
                        // Batches & Movements Tab
                        SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('التشغيلات (Batches)', style: TextStyle(fontWeight: FontWeight.bold)),
                              if (batches.isEmpty)
                                const Text('لا توجد تشغيلات')
                              else
                                ...batches.map(
                                  (b) => ListTile(
                                    dense: true,
                                    title: Text('تشغيلة ${b['batch_no']} — الكمية: ${b['qty']}'),
                                    subtitle: Text('الصلاحية: ${b['expiry_date'] ?? ''} · التكلفة: ${money(b['unit_cost'])}'),
                                  ),
                                ),
                              const Divider(),
                              const Text('سجل الحركة', style: TextStyle(fontWeight: FontWeight.bold)),
                              if (movements.isEmpty)
                                const Text('لا توجد حركات')
                              else
                                ...movements
                                    .take(10)
                                    .map(
                                      (m) => ListTile(
                                        dense: true,
                                        title: Text('${m['type']} — ${m['qty_change'] ?? ''}'),
                                        subtitle: Text('${m['created_at'] ?? ''}'),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value)),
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
