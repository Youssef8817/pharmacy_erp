import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'data/models/stock_batch.dart';
import 'data/models/stock_adjustment.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _adjustReasonController = TextEditingController();
  final _adjustQtyController = TextEditingController();
  StockBatch? _selectedBatch;

  @override
  void dispose() {
    _adjustReasonController.dispose();
    _adjustQtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StockAdjustmentsCubit, StockAdjustmentsState>(
      listener: (context, state) {
        if (state is StockAdjustmentsState && state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!), backgroundColor: Theme.of(context).colorScheme.error),
          );
        }
      },
      child: RefreshIndicator(
        onRefresh: () => context.read<StockBatchesCubit>().load(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('أدوية المخزون', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    BlocBuilder<StockBatchesCubit, StockBatchesState>(
                      builder: (context, batchesState) {
                        if (batchesState.isLoading && batchesState.items.isEmpty) {
                          return const Expanded(child: Center(child: CircularProgressIndicator()));
                        } else if (batchesState.error != null && batchesState.items.isEmpty) {
                          return Expanded(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('خطأ: ${batchesState.error}', style: const TextStyle(color: Colors.red)),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () => context.read<StockBatchesCubit>().load(),
                                    child: const Text('إعادة المحاولة'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          return Expanded(
                            child: batchesState.items.isEmpty
                                ? const Center(child: Text('لا توجد دفعات مخزون', style: TextStyle(color: Colors.grey)))
                                : ListView.builder(
                                    itemCount: batchesState.items.length,
                                    itemBuilder: (_, i) {
                                      final b = batchesState.items[i];
                                      final isExpiring = _isExpiringSoon(b.expiryDate);
                                      final isSelected = _selectedBatch?.id == b.id;
                                      return Card(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                                        child: ListTile(
                                          title: Text('${b.drugNameAr ?? 'دواء #' + b.drugId.toString()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text('رقم الدفعة: ${b.batchNo} · انتهاء: ${b.expiryDate} · التكلفة: ${b.unitCost.toStringAsFixed(2)}'),
                                          trailing: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text('${b.qty}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                              if (isExpiring) const Icon(Icons.warning, color: Colors.orange),
                                            ],
                                          ),
                                          onTap: () => setState(() => _selectedBatch = b),
                                          selected: isSelected,
                                        ),
                                      );
                                    },
                                  ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            _adjustmentPanel(),
          ],
        ),
      ),
    );
  }

  Widget _adjustmentPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('تسوية جرد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _adjustQtyController,
                  decoration: const InputDecoration(
                    labelText: 'الكمية (موجب للزيادة، سالب للنقص)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _adjustReasonController,
                  decoration: const InputDecoration(
                    labelText: 'السبب (مطلوب)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_selectedBatch != null)
            Text('الدفعة المختارة: ${_selectedBatch!.batchNo} (${_selectedBatch!.drugNameAr ?? _selectedBatch!.drugId.toString()})', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          BlocBuilder<StockAdjustmentsCubit, StockAdjustmentsState>(
            builder: (context, state) {
              return SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selectedBatch != null && _adjustQtyController.text.isNotEmpty && _adjustReasonController.text.isNotEmpty && !state.isLoading
                      ? () async {
                          final qty = int.tryParse(_adjustQtyController.text);
                          if (qty == null) return;
                          try {
                            await context.read<StockAdjustmentsCubit>().create(CreateStockAdjustmentRequest(
                              drugId: _selectedBatch!.drugId,
                              batchId: _selectedBatch!.id,
                              qtyChange: qty,
                              reason: _adjustReasonController.text,
                            ));
                            _adjustQtyController.clear();
                            _adjustReasonController.clear();
                            setState(() => _selectedBatch = null);
                            context.read<StockBatchesCubit>().load(refresh: true);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تم تطبيق التسوية بنجاح')),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('فشل التسوية: $e'), backgroundColor: Theme.of(context).colorScheme.error),
                              );
                            }
                          }
                        }
                      : null,
                  child: state.isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('تطبيق التسوية'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  bool _isExpiringSoon(String expiryDate) {
    try {
      final d = DateTime.parse(expiryDate);
      return d.isBefore(DateTime.now().add(const Duration(days: 90)));
    } catch (_) {
      return false;
    }
  }
}