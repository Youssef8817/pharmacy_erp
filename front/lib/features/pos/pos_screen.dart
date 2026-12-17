import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/utils/receipt.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/pos_state.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/l10n/app_localizations.dart';

typedef PayActionReady = void Function(Future<void> Function() action);
typedef FocusActionReady = void Function(VoidCallback action);

String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}

class PosScreen extends StatefulWidget {
  final PayActionReady? onPayActionReady;
  final FocusActionReady? onFocusSearchReady;
  final FocusActionReady? onFocusPaymentReady;
  final FocusActionReady? onDeleteSelectedReady;
  final VoidCallback? onOpenCashbox;

  const PosScreen({
    super.key,
    this.onPayActionReady,
    this.onFocusSearchReady,
    this.onFocusPaymentReady,
    this.onDeleteSelectedReady,
    this.onOpenCashbox,
  });

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _discountController = TextEditingController(text: '0');
  final _amountPaidController = TextEditingController(text: '0');
  final _searchFocusNode = FocusNode();
  final _amountFocusNode = FocusNode();
  int _selectedCartIndex = -1;
  String? _pendingRequestId;

  @override
  void initState() {
    super.initState();
    widget.onPayActionReady?.call(_pay);
    widget.onFocusSearchReady?.call(() => _searchFocusNode.requestFocus());
    widget.onFocusPaymentReady?.call(() => _amountFocusNode.requestFocus());
    widget.onDeleteSelectedReady?.call(_deleteSelectedCartItem);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
      // Shifts gate cash sales: load the current one for the banner/pay flow.
      context.read<ShiftCubit>().loadCurrentShift();
    });
  }

  @override
  void dispose() {
    _discountController.dispose();
    _amountPaidController.dispose();
    _searchFocusNode.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  /// Stable idempotency key for the current cart attempt: retries reuse
  /// it (server returns the original invoice), success/clear rotates it.
  String _requestId() {
    return _pendingRequestId ??=
        '${DateTime.now().microsecondsSinceEpoch}-'
        '${Random.secure().nextInt(1 << 32).toRadixString(16).padLeft(8, '0')}';
  }

  Future<void> _deleteSelectedCartItem() async {
    final cartCubit = context.read<CartCubit>();
    final cart = cartCubit.state;
    if (_selectedCartIndex < 0 || _selectedCartIndex >= cart.items.length) {
      return;
    }
    final item = cart.items[_selectedCartIndex];
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.drugNameAr),
        content: Text('${item.drugNameAr} ×${item.qty}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    cartCubit.removeItem(item.drugId, item.batchId);
    if (mounted) setState(() => _selectedCartIndex = -1);
  }

  void _setGlobalDiscount(String value) {
    final cents = ((double.tryParse(value) ?? 0) * 100).round();
    context.read<CartCubit>().updateDiscount(cents < 0 ? 0 : cents);
  }

  void _setAmountPaid(String value) {
    final cents = ((double.tryParse(value) ?? 0) * 100).round();
    context.read<CartCubit>().setAmountPaid(cents);
  }

  ReceiptData _receiptData({
    required int saleId,
    required String createdAt,
    required CartState cartSnapshot,
    required double serverTotal,
    required double serverDiscount,
  }) {
    final l10n = AppLocalizations.of(context);
    return ReceiptData(
      saleId: saleId,
      createdAt: createdAt,
      lines: cartSnapshot.items
          .map(
            (i) => ReceiptLine(
              name: i.drugNameAr.isNotEmpty
                  ? i.drugNameAr
                  : (i.drugNameEn ?? ''),
              qty: i.qty,
              unitPrice: i.unitPriceCents / 100,
              lineTotal: i.lineTotal / 100,
            ),
          )
          .toList(growable: false),
      subtotal: cartSnapshot.subtotal / 100,
      discount: serverDiscount,
      total: serverTotal,
      amountPaid: cartSnapshot.amountPaidCents / 100,
      change: cartSnapshot.change / 100,
      labels: ReceiptLabels(
        title: l10n.appTitle,
        receiptTitle: l10n.receiptTitle,
        invoiceNo: l10n.invoiceNo,
        date: l10n.dateLabel,
        item: l10n.item,
        quantity: l10n.quantity,
        price: l10n.price,
        total: l10n.totalLabel,
        subtotal: l10n.subtotal,
        discount: l10n.discountLabel,
        paid: l10n.paid,
        change: l10n.changeLabel,
        thankYou: l10n.thankYou,
      ),
      formatMoney: (v) => v.toStringAsFixed(2),
    );
  }

  Future<void> _pay() async {
    final l10n = AppLocalizations.of(context);
    final cartCubit = context.read<CartCubit>();
    final cart = cartCubit.state;
    if (cart.items.isEmpty) return;

    final method = cart.paymentMethod;
    final totalCents = cart.total;
    int? cashCents;
    int? cardCents;
    if (method == 'card') {
      cardCents = totalCents;
      cashCents = 0;
    } else if (method == 'mixed') {
      if (cart.amountPaidCents <= 0 || cart.amountPaidCents >= totalCents) {
        _showSnackBar(
          'الدفع المختلط: أدخل المبلغ النقدي أقل من الإجمالي',
          isError: true,
        );
        return;
      }
      cashCents = cart.amountPaidCents;
      cardCents = totalCents - cart.amountPaidCents;
    } else {
      if (!cart.canPay) {
        _showSnackBar(l10n.amountPaidLessThanTotal, isError: true);
        return;
      }
      cashCents = totalCents;
      cardCents = 0;
    }

    // Cash sales require an open shift (enforced server-side too).
    int? shiftId;
    try {
      final section = context.read<SaasOpsCubit>().state.section(
        'currentShift',
      );
      if (section is Map && section['id'] != null) {
        shiftId = int.tryParse('${section['id']}');
      }
    } catch (_) {}
    if (method != 'card' && shiftId == null) {
      _showSnackBar(l10n.noOpenShift, isError: true);
      return;
    }

    // Snapshot everything the receipt needs before the cart is cleared.
    final snapshot = method == 'card'
        ? cart.copyWith(amountPaidCents: totalCents)
        : (method == 'mixed'
              ? cart.copyWith(amountPaidCents: totalCents)
              : cart);
    final request = CreateSaleRequest(
      items: cart.items
          .map((i) => CreateSaleItemRequest(drugId: i.drugId, qty: i.qty))
          .toList(growable: false),
      discount: cart.effectiveDiscount / 100,
      paymentMethod: method,
      cashAmount: cashCents / 100,
      cardAmount: cardCents / 100,
      shiftId: shiftId,
      clientRequestId: _requestId(),
    );

    final result = await context.read<SalesCubit>().create(request);
    if (!mounted) return;

    switch (result.status) {
      case SalesStatus.loaded:
        final sale = result.sale!;
        try {
          await printReceipt(
            _receiptData(
              saleId: sale.id,
              createdAt: sale.createdAt ?? '',
              cartSnapshot: snapshot,
              serverTotal: sale.total,
              serverDiscount: sale.discount,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          _showSnackBar('${l10n.saleCompleted} — $e', isError: true);
          _resetAfterSale(cartCubit);
          return;
        }
        if (!mounted) return;
        _showSnackBar(l10n.saleCompleted);
        _resetAfterSale(cartCubit);
      case SalesStatus.queuedOffline:
        _showSnackBar(l10n.saleQueuedOffline, isError: true);
        _resetAfterSale(cartCubit);
      case SalesStatus.error:
        _showSnackBar(
          '${l10n.saleFailedPrefix}: ${result.errorMessage ?? ''}',
          isError: true,
        );
      case SalesStatus.initial:
      case SalesStatus.loading:
        break;
    }
  }

  void _resetAfterSale(CartCubit cartCubit) {
    cartCubit.clear();
    _pendingRequestId = null;
    _selectedCartIndex = -1;
    _discountController.text = '0';
    _amountPaidController.text = '0';
    _searchFocusNode.requestFocus();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _clearCart() async {
    context.read<CartCubit>().clear();
    _pendingRequestId = null;
    _selectedCartIndex = -1;
    _discountController.text = '0';
    _amountPaidController.text = '0';
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final search = _SearchSection(focusNode: _searchFocusNode);
    final totals = _TotalsSection(
      discountController: _discountController,
      amountPaidController: _amountPaidController,
      amountFocusNode: _amountFocusNode,
      onSetGlobalDiscount: _setGlobalDiscount,
      onSetAmountPaid: _setAmountPaid,
      onPay: _pay,
      onClear: _clearCart,
    );

    if (width < 700) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ShiftBanner(onOpenCashbox: widget.onOpenCashbox),
          search,
          Expanded(
            child: _CartSection(
              selectedIndex: _selectedCartIndex,
              onSelect: (i) => setState(() => _selectedCartIndex = i),
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(child: totals),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _ShiftBanner(onOpenCashbox: widget.onOpenCashbox),
              search,
              const SizedBox(height: 8),
              Expanded(
                child: _CartSection(
                  selectedIndex: _selectedCartIndex,
                  onSelect: (i) => setState(() => _selectedCartIndex = i),
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(flex: 2, child: SingleChildScrollView(child: totals)),
      ],
    );
  }
}

class _SearchSection extends StatefulWidget {
  final FocusNode focusNode;

  const _SearchSection({required this.focusNode});

  @override
  State<_SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<_SearchSection> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  CancelToken? _cancelToken;
  int _generation = 0;
  int? _addingDrugId;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _cancelToken?.cancel('disposed');
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    // Rebuild so the clear button / empty hint track the text.
    if (mounted) setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = _searchController.text.trim();
      if (query.isNotEmpty) {
        unawaited(_searchDrugs(query));
      } else {
        _generation++;
        _cancelToken?.cancel('cleared');
      }
    });
  }

  Future<void> _searchDrugs(String query) async {
    final generation = ++_generation;
    _cancelToken?.cancel('superseded');
    final token = CancelToken();
    _cancelToken = token;
    await context.read<DrugsCubit>().search(query, cancelToken: token);
    if (!mounted || generation != _generation) return;
    // Results render straight from DrugsCubit state in build().
  }

  Future<void> _addToCart(Drug drug) async {
    if (_addingDrugId != null) return;
    setState(() => _addingDrugId = drug.id);
    try {
      final batch = await context.read<StockBatchesCubit>().fefoFirstBatch(
        drug.id,
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (batch == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.outOfStock}: ${drug.nameAr}')),
        );
        return;
      }
      context.read<CartCubit>().addItem(
        CartItem(
          drugId: drug.id,
          drugNameAr: drug.nameAr,
          drugNameEn: drug.nameEn,
          qty: 1,
          unitPriceCents: drug.priceCents,
          batchId: batch.id,
          batchExpiry: batch.expiryDate ?? '',
        ),
      );
      _searchController.clear();
      widget.focusNode.requestFocus();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _addingDrugId = null);
    }
  }

  void _submitSearch() {
    final state = context.read<DrugsCubit>().state;
    if (state.status != ListStatus.loaded || state.items.isEmpty) {
      unawaited(_searchDrugs(_searchController.text.trim()));
      return;
    }
    final query = _searchController.text.trim();
    final exact =
        state.items.where((d) => d.barcodes.contains(query)).firstOrNull ??
        (state.items.length == 1 ? state.items.first : null);
    if (exact != null) {
      unawaited(_addToCart(exact));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.searchOrBarcode,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              focusNode: widget.focusNode,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submitSearch(),
            ),
            BlocBuilder<DrugsCubit, DrugsState>(
              builder: (context, state) {
                if (state.status == ListStatus.loading &&
                    _searchController.text.isNotEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.status == ListStatus.error &&
                    _searchController.text.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      state.error ?? '',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  );
                }
                if (_searchController.text.isNotEmpty &&
                    state.status == ListStatus.loaded &&
                    state.items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      l10n.noResultsFound,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }
                if (state.items.isEmpty || _searchController.text.isEmpty) {
                  return const SizedBox.shrink();
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: state.items.length,
                    itemBuilder: (_, i) {
                      final drug = state.items[i];
                      final adding = _addingDrugId == drug.id;
                      return ListTile(
                        title: Text(
                          drug.nameAr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          [
                            if (drug.nameEn != null) drug.nameEn!,
                            if (drug.barcodes.isNotEmpty)
                              drug.barcodes.join(', '),
                          ].join(' · '),
                        ),
                        trailing: adding
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                formatCents(drug.priceCents),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        onTap: adding ? null : () => _addToCart(drug),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _CartSection({required this.selectedIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) => previous.items != current.items,
      builder: (context, cart) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.cartTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (cart.items.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.cartEmpty,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (_, i) => InkWell(
                      onTap: () => onSelect(i),
                      child: Container(
                        decoration: BoxDecoration(
                          color: i == selectedIndex
                              ? Theme.of(context).colorScheme.primaryContainer
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _CartItemTile(
                          key: ValueKey(
                            '${cart.items[i].drugId}-${cart.items[i].batchId}',
                          ),
                          item: cart.items[i],
                          onQtyChanged: (qty) =>
                              context.read<CartCubit>().updateQuantity(
                                cart.items[i].drugId,
                                cart.items[i].batchId,
                                qty,
                              ),
                          onRemove: () => context.read<CartCubit>().removeItem(
                            cart.items[i].drugId,
                            cart.items[i].batchId,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CartItemTile extends StatefulWidget {
  final CartItem item;
  final ValueChanged<int> onQtyChanged;
  final VoidCallback onRemove;

  const _CartItemTile({
    super.key,
    required this.item,
    required this.onQtyChanged,
    required this.onRemove,
  });

  @override
  State<_CartItemTile> createState() => _CartItemTileState();
}

class _CartItemTileState extends State<_CartItemTile> {
  late final TextEditingController _qtyController;
  final _qtyFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: '${widget.item.qty}');
  }

  @override
  void didUpdateWidget(_CartItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.qty != oldWidget.item.qty &&
        !_qtyFocusNode.hasFocus &&
        _qtyController.text != '${widget.item.qty}') {
      _qtyController.text = '${widget.item.qty}';
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _qtyFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        widget.item.drugNameAr,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${widget.item.qty} × ${formatCents(widget.item.unitPriceCents)} = '
        '${formatCents(widget.item.lineTotal)}'
        '${widget.item.batchExpiry.isEmpty ? '' : ' · ${widget.item.batchExpiry}'}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 70,
            child: TextField(
              controller: _qtyController,
              focusNode: _qtyFocusNode,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
              ),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              onChanged: (v) {
                final qty = int.tryParse(v);
                if (qty != null) widget.onQtyChanged(qty);
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle, color: Colors.red),
            onPressed: widget.onRemove,
          ),
        ],
      ),
    );
  }
}

class _TotalsSection extends StatelessWidget {
  final TextEditingController discountController;
  final TextEditingController amountPaidController;
  final FocusNode? amountFocusNode;
  final ValueChanged<String> onSetGlobalDiscount;
  final ValueChanged<String> onSetAmountPaid;
  final Future<void> Function() onPay;
  final Future<void> Function() onClear;

  const _TotalsSection({
    required this.discountController,
    required this.amountPaidController,
    this.amountFocusNode,
    required this.onSetGlobalDiscount,
    required this.onSetAmountPaid,
    required this.onPay,
    required this.onClear,
  });

  bool _canPayFor(CartState cart) {
    if (cart.items.isEmpty) return false;
    return switch (cart.paymentMethod) {
      'card' => true,
      'mixed' => cart.amountPaidCents > 0 && cart.amountPaidCents < cart.total,
      _ => cart.canPay,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.totals,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _MoneyRow(l10n.subtotal, formatCents(cart.subtotal)),
              _MoneyRow(
                l10n.discountLabel,
                '-${formatCents(cart.effectiveDiscount)}',
                color: Colors.red,
              ),
              const Divider(),
              _MoneyRow(
                l10n.totalLabel,
                formatCents(cart.total),
                isTotal: true,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.generalDiscount,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: discountController,
                decoration: InputDecoration(
                  labelText: l10n.discountLabel,
                  prefixIcon: const Icon(Icons.percent),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: onSetGlobalDiscount,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.cash,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'cash',
                    label: Text(l10n.cash),
                    icon: const Icon(Icons.money_outlined),
                  ),
                  ButtonSegment(
                    value: 'card',
                    label: Text(l10n.cardPayment),
                    icon: const Icon(Icons.credit_card_outlined),
                  ),
                  ButtonSegment(
                    value: 'mixed',
                    label: Text(l10n.mixedPayment),
                    icon: const Icon(Icons.payments_outlined),
                  ),
                ],
                selected: {cart.paymentMethod},
                onSelectionChanged: (s) =>
                    context.read<CartCubit>().setPaymentMethod(s.first),
              ),
              const SizedBox(height: 12),
              if (cart.paymentMethod != 'card') ...[
                TextField(
                  controller: amountPaidController,
                  focusNode: amountFocusNode,
                  decoration: InputDecoration(
                    labelText: cart.paymentMethod == 'mixed'
                        ? 'المبلغ النقدي (والباقي بطاقة)'
                        : l10n.amountPaidLabel,
                    prefixIcon: const Icon(Icons.payments),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: onSetAmountPaid,
                ),
                const SizedBox(height: 8),
                if (cart.paymentMethod == 'mixed')
                  _MoneyRow(
                    l10n.cardPayment,
                    formatCents(cart.total - cart.amountPaidCents),
                  )
                else
                  _MoneyRow(
                    l10n.changeLabel,
                    formatCents(cart.change),
                    color: cart.change < 0 ? Colors.red : Colors.green,
                  ),
              ] else
                _MoneyRow(l10n.cardPayment, formatCents(cart.total)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _canPayFor(cart) ? onPay : null,
                  icon: const Icon(Icons.print),
                  label: Text(l10n.payAndPrint),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: cart.items.isEmpty ? null : onClear,
                  icon: const Icon(Icons.clear_all),
                  label: Text(l10n.clearCart),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MoneyRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? color;

  const _MoneyRow(this.label, this.value, {this.isTotal = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isTotal ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Live shift status strip above the POS search. Cash cannot be taken
/// without an open shift; card sales remain available.
class _ShiftBanner extends StatelessWidget {
  final VoidCallback? onOpenCashbox;
  const _ShiftBanner({this.onOpenCashbox});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ShiftCubit, ShiftState>(
      buildWhen: (p, c) => p.currentShift != c.currentShift,
      builder: (context, state) {
        final shift = state.currentShift ?? {};
        final hasShift = shift['id'] != null;
        final summary = shift['summary'] is Map
            ? (shift['summary'] as Map).cast<String, dynamic>()
            : const <String, dynamic>{};
        final cashier = shift['user'] is Map
            ? '${(shift['user'] as Map)['name'] ?? ''}'
            : '';
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: hasShift ? Colors.green.shade100 : Colors.red.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                hasShift ? Icons.lock_open : Icons.lock_outline,
                size: 18,
                color: hasShift ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasShift
                      ? 'وردية مفتوحة #${shift['id']} $cashier — المتوقع بالدرج: ${formatCents(((summary['expected_cash'] ?? 0) as num).round())}'
                      : l10n.noOpenShift,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              TextButton.icon(
                onPressed: hasShift
                    ? () => context.read<ShiftCubit>().loadCurrentShift()
                    : onOpenCashbox,
                icon: Icon(
                  hasShift ? Icons.refresh : Icons.lock_open,
                  size: 16,
                ),
                label: Text(hasShift ? 'تحديث' : l10n.openShift),
              ),
            ],
          ),
        );
      },
    );
  }
}
