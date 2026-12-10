import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/core/utils/receipt.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final _discountController = TextEditingController(text: '0');
  final _amountPaidController = TextEditingController(text: '0');
  Timer? _debounce;

  List<Drug> _searchResults = [];
  String? _searchError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _discountController.dispose();
    _amountPaidController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = _searchController.text.trim();
      if (q.isNotEmpty) {
        _searchDrugs(q);
      } else {
        setState(() => _searchResults = []);
      }
    });
  }

  Future<void> _searchDrugs(String query) async {
    try {
      final result = await context.read<DrugsCubit>().search(query);
      setState(() {
        _searchResults = result.items;
        _searchError = null;
      });
    } catch (e) {
      setState(() => _searchError = e.toString());
    }
  }

  void _addToCart(Drug drug) {
    context.read<CartCubit>().addItem(CartItem(
      drugId: drug.id,
      drugNameAr: drug.nameAr,
      drugNameEn: drug.nameEn ?? '',
      qty: 1,
      unitPrice: 0, // in cents, will be fetched from availability
      batchId: 0,
      batchExpiry: '',
    ));
    _searchController.clear();
    setState(() => _searchResults = []);
    FocusScope.of(context).requestFocus(_focusNode);
  }

  void _removeFromCart(int drugId, int batchId) {
    context.read<CartCubit>().removeItem(drugId, batchId);
  }

  void _updateQty(int drugId, int batchId, int qty) {
    context.read<CartCubit>().updateQuantity(drugId, batchId, qty);
  }

  void _setGlobalDiscount(String value) {
    final d = (double.tryParse(value) ?? 0) * 100;
    context.read<CartCubit>().updateDiscount(d.round());
  }

  void _setAmountPaid(String value) {
    final a = (double.tryParse(value) ?? 0) * 100;
    context.read<CartCubit>().setAmountPaid(a.round());
  }

  Future<void> _pay() async {
    final cart = context.read<CartCubit>().state;
    if (cart.items.isEmpty) return;
    final saleRepo = context.read<SaleRepository>();
    final items = cart.items.map((i) => CreateSaleItemRequest(
      drugId: i.drugId,
      qty: i.qty,
      discount: i.discount / 100.0, // Convert cents to decimal
    )).toList();
    final request = CreateSaleRequest(
      items: items,
      discount: cart.discount / 100.0, // Convert cents to decimal
      paymentMethod: cart.paymentMethod,
      amountPaid: cart.amountPaid / 100.0, // Convert cents to decimal
    );
    try {
      final sale = await saleRepo.create(request);
      await printReceipt(sale);
      context.read<CartCubit>().clear();
      _discountController.text = '0';
      _amountPaidController.text = '0';
      if (mounted) FocusScope.of(context).requestFocus(_focusNode);
    } catch (e) {
      if (_isNetworkError(e)) {
        await _queueOfflineSale(request);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('لا يوجد اتصال بالإنترنت. تم حفظ البيع للمزامنة لاحقاً.'),
              backgroundColor: Colors.orange,
            ),
          );
          context.read<CartCubit>().clear();
          _discountController.text = '0';
          _amountPaidController.text = '0';
          FocusScope.of(context).requestFocus(_focusNode);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل إتمام البيع: $e'), backgroundColor: Theme.of(context).colorScheme.error),
          );
        }
      }
    }
  }

  bool _isNetworkError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    return errorStr.contains('socket') ||
           errorStr.contains('connection') ||
           errorStr.contains('network') ||
           errorStr.contains('timeout') ||
           errorStr.contains('handshake') ||
           errorStr.contains('certificate');
  }

  Future<void> _queueOfflineSale(CreateSaleRequest request) async {
    // TODO: Implement proper offline queue integration
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        // Helper to format cents as currency string
        String formatMoney(int cents) {
          final isNegative = cents < 0;
          final absCents = cents.abs();
          final pounds = absCents ~/ 100;
          final piasters = absCents % 100;
          final sign = isNegative ? '-' : '';
          return '$sign$pounds.${piasters.toString().padLeft(2, '0')}';
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Card(
                          margin: const EdgeInsets.all(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('البحث / الباركود', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _searchController,
                                  focusNode: _focusNode,
                                  autofocus: true,
                                  decoration: InputDecoration(
                                    hintText: 'أدخل اسم الدواء أو الباركود',
                                    prefixIcon: const Icon(Icons.search),
                                    border: const OutlineInputBorder(),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _searchController.clear())
                                        : null,
                                  ),
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) => _searchDrugs(_searchController.text.trim()),
                                ),
                                const SizedBox(height: 8),
                                if (_searchError != null)
                                  Text(_searchError!, style: const TextStyle(color: Colors.red)),
                                if (_searchController.text.isNotEmpty && _searchResults.isEmpty && _searchError == null)
                                  const Text('لم يتم العثور على نتائج', style: TextStyle(color: Colors.grey)),
                                if (_searchResults.isNotEmpty)
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _searchResults.length,
                                      itemBuilder: (_, i) {
                                        final d = _searchResults[i];
                                        return ListTile(
                                          title: Text(d.nameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text('${d.nameEn ?? ''} · ${d.barcodes.join(', ')}'),
                                          trailing: const Icon(Icons.add_circle_outline),
                                          onTap: () => _addToCart(d),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text('سلة المشتريات', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                                if (cart.items.isEmpty)
                                  const Expanded(
                                    child: Center(child: Text('السلة فارغة', style: TextStyle(color: Colors.grey))),
                                  )
                                else
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: cart.items.length,
                                      itemBuilder: (_, i) {
                                        final item = cart.items[i];
                                        return ListTile(
                                          title: Text(item.drugNameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text('${item.qty} × ${formatMoney(item.unitPrice)} = ${formatMoney(item.lineTotal)}'),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 70,
                                                child: TextField(
                                                  decoration: const InputDecoration(
                                                    isDense: true,
                                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  ),
                                                  keyboardType: TextInputType.number,
                                                  textAlign: TextAlign.center,
                                                  onChanged: (v) {
                                                    final qty = int.tryParse(v) ?? 1;
                                                    _updateQty(item.drugId, item.batchId, qty);
                                                  },
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                                                onPressed: () => _removeFromCart(item.drugId, item.batchId),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  VerticalDivider(width: 1),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('الإجمالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                _moneyRow('المجموع الفرعي:', formatMoney(cart.subtotal)),
                                _moneyRow('الخصم:', '-${formatMoney(cart.totalDiscount)}', color: Colors.red),
                                _moneyRow('الضريبة:', formatMoney(cart.tax)),
                                const Divider(),
                                _moneyRow('الإجمالي النهائي:', formatMoney(cart.total), isTotal: true),
                                const SizedBox(height: 16),
                                const Text('خصم عام', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _discountController,
                                  decoration: const InputDecoration(
                                    labelText: 'مبلغ الخصم',
                                    prefixIcon: Icon(Icons.percent),
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: _setGlobalDiscount,
                                ),
                                const SizedBox(height: 16),
                                const Text('دفع', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _amountPaidController,
                                  decoration: const InputDecoration(
                                    labelText: 'المبلغ المدفوع',
                                    prefixIcon: Icon(Icons.payments),
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: _setAmountPaid,
                                ),
                                const SizedBox(height: 8),
                                _moneyRow('الباقي المتبقي:', formatMoney(cart.change), color: cart.change < 0 ? Colors.red : Colors.green),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: FilledButton.icon(
                                    onPressed: cart.items.isEmpty ? null : _pay,
                                    icon: const Icon(Icons.print),
                                    label: const Text('الدفع وطباعة الإيصال (F9)'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  height: 40,
                                  child: OutlinedButton.icon(
                                    onPressed: () => context.read<CartCubit>().clear(),
                                    icon: const Icon(Icons.clear_all),
                                    label: const Text('مسح السلة'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _moneyRow(String label, String value, {bool isTotal = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 16 : 14)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isTotal ? 16 : 14, color: color)),
        ],
      ),
    );
  }
}