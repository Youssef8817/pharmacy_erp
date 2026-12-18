import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/searchable_picker.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/supplier.dart';
import 'package:front/features/inventory/cubit/inventory_state.dart';
import 'package:front/features/inventory/cubit/purchases_cubit.dart';
import 'package:front/features/inventory/cubit/stock_adjustments_cubit.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Inventory operations backed by the real stock endpoints:
/// receive (`/stock/receive`), adjust (`/stock/adjust`, queued offline),
/// purchase invoice creation (`/purchases`), low-stock and near-expiry.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Form controllers
  Drug? _selectedReceiveDrug;
  StockBatch? _selectedReceiveBatch;
  final _receiveBatchNo = TextEditingController();
  final _receiveExpiry = TextEditingController();
  final _receiveQty = TextEditingController();

  Drug? _selectedAdjustDrug;
  StockBatch? _selectedAdjustBatch;
  final _adjustQtyChange = TextEditingController();
  final _adjustReason = TextEditingController();

  Supplier? _selectedPurchaseSupplier;
  Drug? _selectedPurchaseDrug;
  final _purchaseQty = TextEditingController();
  final _purchaseUnitCost = TextEditingController();
  final _purchaseExpiry = TextEditingController();
  final _purchaseBatchNo = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockBatchesCubit>().load();
      context.read<SaasOpsCubit>().loadSuppliers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final controller in [
      _receiveBatchNo,
      _receiveExpiry,
      _receiveQty,
      _adjustQtyChange,
      _adjustReason,
      _purchaseQty,
      _purchaseUnitCost,
      _purchaseExpiry,
      _purchaseBatchNo,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _snack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
      ),
    );
  }

  int? _intOf(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  double? _doubleOf(TextEditingController controller) =>
      double.tryParse(controller.text.trim());

  Future<void> _receive() async {
    final l10n = AppLocalizations.of(context);
    final qty = _intOf(_receiveQty);
    final expiry = _receiveExpiry.text.trim();

    if (_selectedReceiveDrug == null || qty == null || qty <= 0 || expiry.isEmpty) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }

    final drug = _selectedReceiveDrug!;

    try {
      await context.read<StockBatchesCubit>().receive(
        ReceiveStockRequest(
          drugId: drug.id,
          batchNo: _receiveBatchNo.text.trim(),
          expiryDate: expiry,
          qty: qty,
        ),
      );
      _snack(l10n.stockReceived);
      _clearReceiveForm();
    } catch (e) {
      _snack('${l10n.operationFailedPrefix}: ${userMessageOf(e)}', isError: true);
    }
  }

  void _clearReceiveForm() {
    setState(() {
      _selectedReceiveDrug = null;
      _selectedReceiveBatch = null;
      _receiveBatchNo.clear();
      _receiveExpiry.clear();
      _receiveQty.clear();
    });
  }

  Future<void> _adjust() async {
    final l10n = AppLocalizations.of(context);
    final qtyChange = _intOf(_adjustQtyChange);
    final reason = _adjustReason.text.trim();

    if (_selectedAdjustDrug == null || _selectedAdjustBatch == null || qtyChange == null || qtyChange == 0 || reason.isEmpty) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }

    final drug = _selectedAdjustDrug!;
    final batch = _selectedAdjustBatch!;

    final currentQty = batch.qty;
    if (qtyChange < 0 && qtyChange.abs() > currentQty) {
      _snack('${l10n.adjustmentBelowZero}: ${currentQty}', isError: true);
      return;
    }

    try {
      await context.read<StockAdjustmentsCubit>().create(
        CreateStockAdjustmentRequest(
          drugId: drug.id,
          batchId: batch.id,
          qtyChange: qtyChange,
          reason: reason,
        ),
      );
      _snack(l10n.adjustmentSaved);
      _clearAdjustForm();
    } catch (e) {
      _snack('${l10n.operationFailedPrefix}: ${userMessageOf(e)}', isError: true);
    }
  }

  void _clearAdjustForm() {
    setState(() {
      _selectedAdjustDrug = null;
      _selectedAdjustBatch = null;
      _adjustQtyChange.clear();
      _adjustReason.clear();
    });
  }

  Future<void> _purchase() async {
    final l10n = AppLocalizations.of(context);
    final qty = _intOf(_purchaseQty);
    final unitCost = _doubleOf(_purchaseUnitCost);
    final expiry = _purchaseExpiry.text.trim();

    if (_selectedPurchaseDrug == null || qty == null || qty <= 0 || expiry.isEmpty) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }

    final drug = _selectedPurchaseDrug!;

    try {
      await context.read<PurchasesCubit>().create(
        CreatePurchaseRequest(
          supplierId: _selectedPurchaseSupplier?.id,
          items: [
            CreatePurchaseItemRequest(
              drugId: drug.id,
              qty: qty,
              unitCost: unitCost,
              batchNo: _purchaseBatchNo.text.trim().isEmpty ? null : _purchaseBatchNo.text.trim(),
              expiryDate: expiry,
            ),
          ],
        ),
      );
      _snack(l10n.purchaseCreated);
      _clearPurchaseForm();
    } catch (e) {
      _snack('${l10n.operationFailedPrefix}: ${userMessageOf(e)}', isError: true);
    }
  }

  void _clearPurchaseForm() {
    setState(() {
      _selectedPurchaseSupplier = null;
      _selectedPurchaseDrug = null;
      _purchaseQty.clear();
      _purchaseUnitCost.clear();
      _purchaseExpiry.clear();
      _purchaseBatchNo.clear();
    });
  }

  Future<void> _pickExpiryDate(TextEditingController controller) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 3650)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.electricTeal,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null && mounted) {
      controller.text = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventoryTitle),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.refreshCw, size: DesignTokens.iconMd),
            tooltip: l10n.refresh,
            onPressed: () => context.read<StockBatchesCubit>().load(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: l10n.receiveStock),
            Tab(text: l10n.adjustStock),
            Tab(text: l10n.createPurchase),
            Tab(text: l10n.alerts),
          ],
        ),
      ),
      body: BlocBuilder<StockBatchesCubit, StockBatchesState>(
        builder: (context, state) {
          if (state.status == InventoryStatus.loading &&
              state.lowStock.isEmpty &&
              state.nearExpiry.isEmpty) {
            return _buildLoadingState();
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildReceiveTab(l10n, state),
              _buildAdjustTab(l10n, state),
              _buildPurchaseTab(l10n, state),
              _buildAlertsTab(l10n, state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      children: [
        SkeletonKpiCard(),
        SizedBox(height: DesignTokens.space4),
        SkeletonKpiCard(),
        SizedBox(height: DesignTokens.space4),
        SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 3),
        SizedBox(height: DesignTokens.space3),
        SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 3),
        SizedBox(height: DesignTokens.space3),
        SkeletonCard(hasImage: false, hasAction: false, subtitleLines: 3),
      ],
    );
  }

  Widget _buildReceiveTab(AppLocalizations l10n, StockBatchesState state) {
    return _buildFormTab(
      title: l10n.receiveStock,
      icon: LucideIcons.truck,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrugSearchablePicker(
            label: l10n.drugId,
            hint: 'اختر الدواء',
            initialDrug: _selectedReceiveDrug,
            onChanged: (drug) => setState(() {
              _selectedReceiveDrug = drug;
              _selectedReceiveBatch = null;
            }),
            validator: (drug) => drug == null ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          BatchSearchablePicker(
            label: l10n.batchShort,
            hint: 'اختر التشغيلة (اختياري)',
            initialBatch: _selectedReceiveBatch,
            onChanged: (batch) => setState(() => _selectedReceiveBatch = batch),
            drugIdFilter: _selectedReceiveDrug?.id,
            enabled: true,
          ),
          SizedBox(height: DesignTokens.space3),
          _buildDateField(
            controller: _receiveExpiry,
            label: l10n.expiryDate,
            hint: 'تاريخ الانتهاء',
            onTap: () => _pickExpiryDate(_receiveExpiry),
            validator: (v) => v?.isEmpty ?? true ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          _buildNumberField(
            controller: _receiveQty,
            label: l10n.quantity,
            hint: 'الكمية',
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v?.isEmpty ?? true) return l10n.requiredField;
              final n = int.tryParse(v!);
              if (n == null || n <= 0) return l10n.invalidNumber;
              return null;
            },
          ),
          SizedBox(height: DesignTokens.space3),
          _buildTextField(
            controller: _receiveBatchNo,
            label: l10n.batchNo,
            hint: 'رقم التشغيلة (اختياري)',
          ),
          SizedBox(height: DesignTokens.space5),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _receive,
                  icon: Icon(LucideIcons.check, size: DesignTokens.iconSm),
                  label: Text(l10n.submit),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
              SizedBox(width: DesignTokens.space3),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearReceiveForm,
                  icon: Icon(LucideIcons.rotateCcw, size: DesignTokens.iconSm),
                  label: Text(l10n.clear),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustTab(AppLocalizations l10n, StockBatchesState state) {
    return _buildFormTab(
      title: l10n.adjustStock,
      icon: LucideIcons.minusCircle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrugSearchablePicker(
            label: l10n.drugId,
            hint: 'اختر الدواء',
            initialDrug: _selectedAdjustDrug,
            onChanged: (drug) => setState(() {
              _selectedAdjustDrug = drug;
              _selectedAdjustBatch = null;
            }),
            validator: (drug) => drug == null ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          BatchSearchablePicker(
            label: l10n.batchShort,
            hint: 'اختر التشغيلة',
            initialBatch: _selectedAdjustBatch,
            onChanged: (batch) => setState(() => _selectedAdjustBatch = batch),
            drugIdFilter: _selectedAdjustDrug?.id,
            validator: (batch) => batch == null ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          _buildNumberField(
            controller: _adjustQtyChange,
            label: l10n.qtyChange,
            hint: 'تغيير الكمية (موجب أو سالب)',
            keyboardType: TextInputType.numberWithOptions(signed: true),
            validator: (v) {
              if (v?.isEmpty ?? true) return l10n.requiredField;
              final n = int.tryParse(v!);
              if (n == null || n == 0) return l10n.invalidNumber;
              return null;
            },
          ),
          SizedBox(height: DesignTokens.space3),
          _buildTextField(
            controller: _adjustReason,
            label: l10n.reason,
            hint: 'سبب التسوية',
            maxLines: 2,
            validator: (v) => v?.trim().isEmpty ?? true ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space5),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _adjust,
                  icon: Icon(LucideIcons.check, size: DesignTokens.iconSm),
                  label: Text(l10n.submit),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
              SizedBox(width: DesignTokens.space3),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearAdjustForm,
                  icon: Icon(LucideIcons.rotateCcw, size: DesignTokens.iconSm),
                  label: Text(l10n.clear),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseTab(AppLocalizations l10n, StockBatchesState state) {
    return _buildFormTab(
      title: l10n.createPurchase,
      icon: LucideIcons.shoppingCart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SupplierSearchablePicker(
            label: l10n.supplierIdOptional,
            hint: 'اختر المورد (اختياري)',
            initialSupplier: _selectedPurchaseSupplier,
            onChanged: (supplier) => setState(() => _selectedPurchaseSupplier = supplier),
          ),
          SizedBox(height: DesignTokens.space3),
          DrugSearchablePicker(
            label: l10n.drugId,
            hint: 'اختر الدواء',
            initialDrug: _selectedPurchaseDrug,
            onChanged: (drug) => setState(() => _selectedPurchaseDrug = drug),
            validator: (drug) => drug == null ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          Row(
            children: [
              Expanded(
                child: _buildNumberField(
                  controller: _purchaseQty,
                  label: l10n.quantity,
                  hint: 'الكمية',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v?.isEmpty ?? true) return l10n.requiredField;
                    final n = int.tryParse(v!);
                    if (n == null || n <= 0) return l10n.invalidNumber;
                    return null;
                  },
                ),
              ),
              SizedBox(width: DesignTokens.space3),
              Expanded(
                child: _buildNumberField(
                  controller: _purchaseUnitCost,
                  label: l10n.unitCost,
                  hint: 'تكلفة الوحدة',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          SizedBox(height: DesignTokens.space3),
          _buildDateField(
            controller: _purchaseExpiry,
            label: l10n.expiryDate,
            hint: 'تاريخ الانتهاء',
            onTap: () => _pickExpiryDate(_purchaseExpiry),
            validator: (v) => v?.isEmpty ?? true ? l10n.requiredField : null,
          ),
          SizedBox(height: DesignTokens.space3),
          _buildTextField(
            controller: _purchaseBatchNo,
            label: l10n.batchNo,
            hint: 'رقم التشغيلة (اختياري)',
          ),
          SizedBox(height: DesignTokens.space5),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _purchase,
                  icon: Icon(LucideIcons.check, size: DesignTokens.iconSm),
                  label: Text(l10n.submit),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
              SizedBox(width: DesignTokens.space3),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearPurchaseForm,
                  icon: Icon(LucideIcons.rotateCcw, size: DesignTokens.iconSm),
                  label: Text(l10n.clear),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsTab(AppLocalizations l10n, StockBatchesState state) {
    final lowStock = state.lowStock;
    final nearExpiry = state.nearExpiry;

    if (lowStock.isEmpty && nearExpiry.isEmpty) {
      return EmptyState.noData(
        title: 'لا توجد تنبيهات',
        message: 'جميع الأصناف في حالة جيدة، لا يوجد مخزون منخفض أو منتجات قريبة من الانتهاء',
        actionLabel: 'تحديث',
        onAction: () => context.read<StockBatchesCubit>().load(),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => context.read<StockBatchesCubit>().load(),
      child: ListView(
        padding: EdgeInsets.all(DesignTokens.screenPadding),
        children: [
          if (lowStock.isNotEmpty) ...[
            _buildAlertSection(
              title: l10n.lowStockTitle,
              icon: LucideIcons.alertTriangle,
              iconColor: AppColors.warningAmber,
              count: lowStock.length,
              children: lowStock.map((item) => _buildLowStockTile(item, l10n)).toList(),
            ),
            SizedBox(height: DesignTokens.space4),
          ],
          if (nearExpiry.isNotEmpty) ...[
            _buildAlertSection(
              title: l10n.nearExpiryTitle,
              icon: LucideIcons.clock,
              iconColor: AppColors.errorCoral,
              count: nearExpiry.length,
              children: nearExpiry.map((batch) => _buildNearExpiryTile(batch, l10n)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAlertSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required int count,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(DesignTokens.cardPadding),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(DesignTokens.space2),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                  ),
                  child: Icon(icon, color: iconColor, size: DesignTokens.iconMd),
                ),
                SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: DesignTokens.weightBold,
                        ),
                      ),
                      Text(
                        '$count ${count == 1 ? 'عنصر' : 'عناصر'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: DesignTokens.space3,
                    vertical: DesignTokens.space1,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
                  ),
                  child: Text(
                    'تحتاج إجراء',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: iconColor,
                      fontWeight: DesignTokens.weightSemiBold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLowStockTile(dynamic item, AppLocalizations l10n) {

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      leading: Container(
        padding: EdgeInsets.all(DesignTokens.space2),
        decoration: BoxDecoration(
          color: AppColors.warningAmber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        child: Icon(LucideIcons.alertTriangle, color: AppColors.warningAmber, size: DesignTokens.iconMd),
      ),
      title: Text(
        'دواء #${item.drugId}',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: DesignTokens.weightSemiBold,
        ),
      ),
      subtitle: Text(
        'المخزون الحالي: ${item.totalQty} · الحد الأدنى: ${item.minQty ?? 'غير محدد'}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: FilledButton.tonal(
        onPressed: () {
          _tabController.animateTo(0);
          // Pre-fill the receive form with this drug
          // This would need integration with the cubit to fetch drug details
        },
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.warningAmber.withValues(alpha: 0.1),
          foregroundColor: AppColors.warningAmber,
          padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space1),
        ),
        child: Text('استلام'),
      ),
    );
  }

  Widget _buildNearExpiryTile(dynamic batch, AppLocalizations l10n) {
    final expiryDate = batch.expiryDate != null ? DateTime.tryParse(batch.expiryDate!) : null;
    final daysUntilExpiry = expiryDate != null
        ? expiryDate.difference(DateTime.now()).inDays
        : null;
    final isExpired = daysUntilExpiry != null && daysUntilExpiry < 0;
    final isCritical = daysUntilExpiry != null && daysUntilExpiry <= 30;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: DesignTokens.cardPadding,
        vertical: DesignTokens.space1,
      ),
      leading: Container(
        padding: EdgeInsets.all(DesignTokens.space2),
        decoration: BoxDecoration(
          color: (isExpired ? AppColors.errorCoral : AppColors.warningAmber).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        child: Icon(
          isExpired ? LucideIcons.alertCircle : LucideIcons.clock,
          color: isExpired ? AppColors.errorCoral : AppColors.warningAmber,
          size: DesignTokens.iconMd,
        ),
      ),
      title: Text(
        'دواء #${batch.drugId} · تشغيلة: ${batch.batchNo}',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: DesignTokens.weightSemiBold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الكمية: ${batch.qty} · انتهاء: ${batch.expiryDate ?? 'غير محدد'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (daysUntilExpiry != null)
            Container(
              margin: EdgeInsets.only(top: DesignTokens.space1),
              padding: EdgeInsets.symmetric(
                horizontal: DesignTokens.space2,
                vertical: DesignTokens.space1,
              ),
              decoration: BoxDecoration(
                color: (isExpired ? AppColors.errorCoral : AppColors.warningAmber).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
              ),
              child: Text(
                isExpired
                    ? 'منتهية منذ ${daysUntilExpiry.abs()} يوم'
                    : 'تنتهي خلال $daysUntilExpiry يوم',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isExpired ? AppColors.errorCoral : AppColors.warningAmber,
                  fontWeight: DesignTokens.weightSemiBold,
                ),
              ),
            ),
        ],
      ),
      trailing: isCritical
          ? FilledButton.tonal(
              onPressed: () {
                // Navigate to adjust tab with this batch pre-selected
                _tabController.animateTo(1);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.errorCoral.withValues(alpha: 0.1),
                foregroundColor: AppColors.errorCoral,
                padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space1),
              ),
              child: Text(isExpired ? 'تسوية' : 'مراجعة'),
            )
          : null,
    );
  }

  Widget _buildFormTab({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(DesignTokens.screenPadding),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(DesignTokens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(DesignTokens.space2),
                    decoration: BoxDecoration(
                      color: AppColors.electricTeal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                    ),
                    child: Icon(icon, color: AppColors.electricTeal, size: DesignTokens.iconMd),
                  ),
                  SizedBox(width: DesignTokens.space3),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: DesignTokens.weightBold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: DesignTokens.space5),
              child,
            ],
          ),
        ),
      ),
    );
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
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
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
        prefixIcon: Icon(LucideIcons.calendar, size: DesignTokens.iconMd),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
      ),
      validator: validator,
    );
  }
}