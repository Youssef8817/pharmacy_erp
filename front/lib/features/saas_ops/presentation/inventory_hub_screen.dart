import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/core/widgets/searchable_picker.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/supplier.dart';
import 'package:front/features/inventory/cubit/inventory_state.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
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
    c.loadSuppliers();
    context.read<DrugsCubit>().load();
  }

  List<Map<String, dynamic>> _list(SaasOpsState s, String key) {
    final raw = s.section(key);
    return raw is List ? raw.cast<Map<String, dynamic>>() : const [];
  }

  Future<void> _receive() async {
    Drug? selectedDrug;
    StockBatch? selectedBatch;
    Supplier? selectedSupplier;
    final batchNo = TextEditingController();
    final expiryDate = TextEditingController();
    final qty = TextEditingController();
    final unitCost = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('استلام مخزون يدوي'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BlocBuilder<DrugsCubit, DrugsState>(
                    builder: (context, drugsState) {
                      return DrugSearchablePicker(
                        label: 'المنتج',
                        hint: 'ابحث بالاسم أو الباركود',
                        initialDrug: selectedDrug,
                        onChanged: (drug) {
                          setState(() {
                            selectedDrug = drug;
                            selectedBatch = null;
                          });
                        },
                        validator: (drug) => drug == null ? 'اختر منتج' : null,
                        enabled: true,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<StockBatchesCubit, StockBatchesState>(
                    builder: (context, batchesState) {
                      return BatchSearchablePicker(
                        label: 'التشغيلة',
                        hint: 'اختر تشغيلة (اختياري - سيتم إنشاء جديدة إن تركت فارغاً)',
                        initialBatch: selectedBatch,
                        onChanged: (batch) =>
                            setState(() => selectedBatch = batch),
                        drugIdFilter: selectedDrug?.id,
                        enabled: selectedDrug != null,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildDateField(
                    controller: expiryDate,
                    label: 'تاريخ الصلاحية',
                    hint: 'YYYY-MM-DD',
                    onTap: () => _pickExpiryDate(ctx, expiryDate),
                    validator: (v) =>
                        v?.isEmpty ?? true ? 'أدخل تاريخ الصلاحية' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildNumberField(
                    controller: qty,
                    label: 'الكمية',
                    hint: 'الكمية',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'أدخل الكمية';
                      final n = int.tryParse(v!);
                      if (n == null || n <= 0) return 'كمية غير صالحة';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildNumberField(
                    controller: unitCost,
                    label: 'تكلفة الوحدة',
                    hint: 'تكلفة الوحدة',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<SaasOpsCubit, SaasOpsState>(
                    builder: (context, saasState) {
                      return SupplierSearchablePicker(
                        label: 'المورد (اختياري)',
                        hint: 'اختر المورد',
                        initialSupplier: selectedSupplier,
                        onChanged: (supplier) =>
                            setState(() => selectedSupplier = supplier),
                        enabled: true,
                      );
                    },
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
                if (selectedDrug == null ||
                    qty.text.isEmpty ||
                    expiryDate.text.isEmpty) {
                  snack(ctx, 'أكمل الحقول المطلوبة', isError: true);
                  return;
                }
                try {
                  await context.read<SaasOpsCubit>().receiveStock({
                    'drug_id': selectedDrug!.id,
                    'batch_no': batchNo.text.trim().isEmpty
                        ? null
                        : batchNo.text.trim(),
                    'expiry_date': expiryDate.text.trim(),
                    'qty': int.parse(qty.text),
                    'unit_cost': double.tryParse(unitCost.text) ?? 0,
                    if (selectedSupplier != null)
                      'supplier_id': selectedSupplier!.id,
                  });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم الاستلام وتسجيل حركة مخزنية');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('استلام'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _adjust() async {
    Drug? selectedDrug;
    StockBatch? selectedBatch;
    final qtyChange = TextEditingController();
    final reason = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('تسوية مخزون'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BlocBuilder<DrugsCubit, DrugsState>(
                    builder: (context, drugsState) {
                      return DrugSearchablePicker(
                        label: 'المنتج',
                        hint: 'ابحث بالاسم أو الباركود',
                        initialDrug: selectedDrug,
                        onChanged: (drug) {
                          setState(() {
                            selectedDrug = drug;
                            selectedBatch = null;
                          });
                        },
                        validator: (drug) => drug == null ? 'اختر منتج' : null,
                        enabled: true,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<StockBatchesCubit, StockBatchesState>(
                    builder: (context, batchesState) {
                      return BatchSearchablePicker(
                        label: 'التشغيلة',
                        hint: 'اختر التشغيلة',
                        initialBatch: selectedBatch,
                        onChanged: (batch) =>
                            setState(() => selectedBatch = batch),
                        drugIdFilter: selectedDrug?.id,
                        validator: (batch) =>
                            batch == null ? 'اختر تشغيلة' : null,
                        enabled: selectedDrug != null,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildNumberField(
                    controller: qtyChange,
                    label: 'تغيير الكمية (+/-)',
                    hint: 'مثال: 10 أو -5',
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'أدخل التغيير';
                      final n = int.tryParse(v!);
                      if (n == null || n == 0) return 'قيمة غير صالحة';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: reason,
                    label: 'سبب التسوية',
                    hint: 'مثال: تلف، هدية، عينات، خطأ عد',
                    maxLines: 2,
                    validator: (v) =>
                        v?.trim().isEmpty ?? true ? 'أدخل السبب' : null,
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
                if (selectedDrug == null ||
                    selectedBatch == null ||
                    qtyChange.text.isEmpty ||
                    reason.text.isEmpty) {
                  snack(ctx, 'أكمل جميع الحقول', isError: true);
                  return;
                }
                try {
                  await context.read<SaasOpsCubit>().adjustStock({
                    'drug_id': selectedDrug!.id,
                    'batch_id': selectedBatch!.id,
                    'qty_change': int.parse(qtyChange.text),
                    'reason': reason.text.trim(),
                  });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم التسوية وتسجيل حركة مخزنية');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('تسوية'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickExpiryDate(
    BuildContext dialogContext,
    TextEditingController controller,
  ) async {
    final date = await showDatePicker(
      context: dialogContext,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date != null && mounted) {
      controller.text =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.number,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.calendar_today),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
      ),
      validator: validator,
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
