import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/inventory/cubit/inventory_state.dart';
import 'package:front/features/inventory/cubit/purchases_cubit.dart';
import 'package:front/features/inventory/cubit/stock_adjustments_cubit.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/l10n/app_localizations.dart';

/// Inventory operations backed by the real stock endpoints:
/// receive (`/stock/receive`), adjust (`/stock/adjust`, queued offline),
/// purchase invoice creation (`/purchases`), low-stock and near-expiry.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _receiveDrugId = TextEditingController();
  final _receiveBatchNo = TextEditingController();
  final _receiveExpiry = TextEditingController();
  final _receiveQty = TextEditingController();

  final _adjustDrugId = TextEditingController();
  final _adjustBatchId = TextEditingController();
  final _adjustQtyChange = TextEditingController();
  final _adjustReason = TextEditingController();

  final _purchaseDrugId = TextEditingController();
  final _purchaseQty = TextEditingController();
  final _purchaseUnitCost = TextEditingController();
  final _purchaseExpiry = TextEditingController();
  final _purchaseBatchNo = TextEditingController();
  final _purchaseSupplierId = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockBatchesCubit>().load();
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _receiveDrugId,
      _receiveBatchNo,
      _receiveExpiry,
      _receiveQty,
      _adjustDrugId,
      _adjustBatchId,
      _adjustQtyChange,
      _adjustReason,
      _purchaseDrugId,
      _purchaseQty,
      _purchaseUnitCost,
      _purchaseExpiry,
      _purchaseBatchNo,
      _purchaseSupplierId,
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
      ),
    );
  }

  int? _intOf(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  Future<void> _receive() async {
    final l10n = AppLocalizations.of(context);
    final drugId = _intOf(_receiveDrugId);
    final qty = _intOf(_receiveQty);
    final expiry = _receiveExpiry.text.trim();
    if (drugId == null || qty == null || qty <= 0 || expiry.isEmpty) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }
    try {
      await context.read<StockBatchesCubit>().receive(
        ReceiveStockRequest(
          drugId: drugId,
          batchNo: _receiveBatchNo.text.trim(),
          expiryDate: expiry,
          qty: qty,
        ),
      );
      _snack(l10n.stockReceived);
    } catch (e) {
      _snack(
        '${l10n.operationFailedPrefix}: ${userMessageOf(e)}',
        isError: true,
      );
    }
  }

  Future<void> _adjust() async {
    final l10n = AppLocalizations.of(context);
    final drugId = _intOf(_adjustDrugId);
    final batchId = _intOf(_adjustBatchId);
    final qtyChange = _intOf(_adjustQtyChange);
    if (drugId == null || batchId == null || qtyChange == null) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }
    try {
      await context.read<StockAdjustmentsCubit>().create(
        CreateStockAdjustmentRequest(
          drugId: drugId,
          batchId: batchId,
          qtyChange: qtyChange,
          reason: _adjustReason.text.trim(),
        ),
      );
      _snack(l10n.adjustmentSaved);
    } catch (e) {
      _snack(
        '${l10n.operationFailedPrefix}: ${userMessageOf(e)}',
        isError: true,
      );
    }
  }

  Future<void> _purchase() async {
    final l10n = AppLocalizations.of(context);
    final drugId = _intOf(_purchaseDrugId);
    final qty = _intOf(_purchaseQty);
    if (drugId == null || qty == null || qty <= 0) {
      _snack(l10n.invalidNumber, isError: true);
      return;
    }
    try {
      await context.read<PurchasesCubit>().create(
        CreatePurchaseRequest(
          supplierId: _purchaseSupplierId.text.trim().isEmpty
              ? null
              : _intOf(_purchaseSupplierId),
          items: [
            CreatePurchaseItemRequest(
              drugId: drugId,
              qty: qty,
              unitCost: double.tryParse(_purchaseUnitCost.text.trim()),
              batchNo: _purchaseBatchNo.text.trim().isEmpty
                  ? null
                  : _purchaseBatchNo.text.trim(),
              expiryDate: _purchaseExpiry.text.trim(),
            ),
          ],
        ),
      );
      _snack(l10n.purchaseCreated);
    } catch (e) {
      _snack(
        '${l10n.operationFailedPrefix}: ${userMessageOf(e)}',
        isError: true,
      );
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
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () => context.read<StockBatchesCubit>().load(),
          ),
        ],
      ),
      body: BlocBuilder<StockBatchesCubit, StockBatchesState>(
        builder: (context, state) {
          if (state.status == InventoryStatus.loading &&
              state.lowStock.isEmpty &&
              state.nearExpiry.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (state.error != null) _ErrorBanner(message: state.error!),
              _SectionCard(
                title: l10n.lowStockTitle,
                emptyMessage: l10n.noData,
                child: Column(
                  children: [
                    for (final item in state.lowStock)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.warning_amber),
                        title: Text('${l10n.drugId}: ${item.drugId}'),
                        trailing: Text('${item.totalQty}'),
                      ),
                  ],
                ),
              ),
              _SectionCard(
                title: l10n.nearExpiryTitle,
                emptyMessage: l10n.noData,
                child: Column(
                  children: [
                    for (final batch in state.nearExpiry)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.event_busy),
                        title: Text(
                          '${l10n.drugId}: ${batch.drugId} · '
                          '${l10n.batchShort}: ${batch.batchNo}',
                        ),
                        subtitle: Text(
                          '${l10n.expiryShort}: ${batch.expiryDate ?? ''}',
                        ),
                        trailing: Text('${batch.qty}'),
                      ),
                  ],
                ),
              ),
              _FormCard(
                title: l10n.receiveStock,
                fields: [
                  _field(_receiveDrugId, l10n.drugId, TextInputType.number),
                  _field(_receiveBatchNo, l10n.batchNo),
                  _field(_receiveExpiry, l10n.expiryDate),
                  _field(_receiveQty, l10n.quantity, TextInputType.number),
                ],
                buttonLabel: l10n.submit,
                onSubmit: _receive,
              ),
              _FormCard(
                title: l10n.adjustStock,
                fields: [
                  _field(_adjustDrugId, l10n.drugId, TextInputType.number),
                  _field(_adjustBatchId, l10n.batchShort, TextInputType.number),
                  _field(
                    _adjustQtyChange,
                    l10n.qtyChange,
                    const TextInputType.numberWithOptions(signed: true),
                  ),
                  _field(_adjustReason, l10n.reason),
                ],
                buttonLabel: l10n.submit,
                onSubmit: _adjust,
              ),
              _FormCard(
                title: l10n.createPurchase,
                fields: [
                  _field(
                    _purchaseSupplierId,
                    l10n.supplierIdOptional,
                    TextInputType.number,
                  ),
                  _field(_purchaseDrugId, l10n.drugId, TextInputType.number),
                  _field(_purchaseQty, l10n.quantity, TextInputType.number),
                  _field(
                    _purchaseUnitCost,
                    l10n.unitCost,
                    const TextInputType.numberWithOptions(decimal: true),
                  ),
                  _field(_purchaseBatchNo, l10n.batchNo),
                  _field(_purchaseExpiry, l10n.expiryDate),
                ],
                buttonLabel: l10n.submit,
                onSubmit: _purchase,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, [
    TextInputType? keyboardType,
  ]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType ?? TextInputType.text,
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(message),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String emptyMessage;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.emptyMessage,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hasChildren =
        child is Column && (child as Column).children.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            hasChildren
                ? child
                : Text(
                    emptyMessage,
                    style: const TextStyle(color: Colors.grey),
                  ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final String title;
  final List<Widget> fields;
  final String buttonLabel;
  final VoidCallback onSubmit;

  const _FormCard({
    required this.title,
    required this.fields,
    required this.buttonLabel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            for (final field in fields) ...[field, const SizedBox(height: 8)],
            FilledButton(onPressed: onSubmit, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
