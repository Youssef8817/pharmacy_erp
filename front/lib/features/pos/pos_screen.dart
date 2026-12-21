import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/utils/receipt.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/pos_state.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
            child: Text(l10n.delete),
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
        _amountFocusNode.requestFocus();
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

    final shiftCubit = context.read<ShiftCubit>();
    int? shiftIdOf(Map<String, dynamic>? s) =>
        s?['id'] == null ? null : int.tryParse('${s!['id']}');
    var shiftId = shiftIdOf(shiftCubit.state.currentShift);
    if (shiftId == null) {
      await shiftCubit.loadCurrentShift();
      if (!mounted) return;
      shiftId = shiftIdOf(shiftCubit.state.currentShift);
    }
    if (method != 'card' && shiftId == null) {
      _showSnackBar(l10n.noOpenShift, isError: true);
      return;
    }

    final snapshot = method == 'card'
        ? cart.copyWith(amountPaidCents: totalCents)
        : (method == 'mixed'
              ? cart.copyWith(amountPaidCents: cart.amountPaidCents)
              : cart);
    _pendingRequestId = null;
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
        unawaited(shiftCubit.loadCurrentShift());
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
        _showSnackBar(
          l10n.saleCompleted,
          actionLabel: l10n.invoiceView,
          onAction: () => context.go('/invoices/${sale.id}'),
        );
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

  void _showSnackBar(
    String message, {
    bool isError = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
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
              SizedBox(height: DesignTokens.space2),
              Expanded(
                child: _CartSection(
                  selectedIndex: _selectedCartIndex,
                  onSelect: (i) => setState(() => _selectedCartIndex = i),
                ),
              ),
            ],
          ),
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: Theme.of(context).dividerColor,
        ),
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
    if (mounted) setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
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
      margin: EdgeInsets.all(DesignTokens.screenPadding),
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.search,
                  size: DesignTokens.iconMd,
                  color: AppColors.electricTeal,
                ),
                SizedBox(width: DesignTokens.space2),
                Text(
                  l10n.searchOrBarcode,
                  style: TextStyle(
                    fontWeight: DesignTokens.weightBold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            TextField(
              key: const ValueKey('pos-search'),
              controller: _searchController,
              focusNode: widget.focusNode,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: Icon(LucideIcons.search, size: DesignTokens.iconMd),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(LucideIcons.x, size: DesignTokens.iconSm),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submitSearch(),
            ),
            BlocBuilder<DrugsCubit, DrugsState>(
              builder: (context, state) {
                if (state.status == ListStatus.loading &&
                    _searchController.text.isNotEmpty) {
                  return Padding(
                    padding: EdgeInsets.all(DesignTokens.cardPadding),
                    child: LoadingState(message: 'جاري البحث...'),
                  );
                }
                if (state.status == ListStatus.error &&
                    _searchController.text.isNotEmpty) {
                  return Padding(
                    padding: EdgeInsets.all(DesignTokens.cardPadding),
                    child: ErrorState.generic(
                      message: state.error ?? '',
                      onRetry: () =>
                          _searchDrugs(_searchController.text.trim()),
                    ),
                  );
                }
                if (_searchController.text.isNotEmpty &&
                    state.status == ListStatus.loaded &&
                    state.items.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.all(DesignTokens.cardPadding),
                    child: EmptyState.noSearchResults(
                      query: _searchController.text,
                      onAction: () => _searchController.clear(),
                    ),
                  );
                }
                if (state.items.isEmpty || _searchController.text.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _DrugSearchResults(
                  drugs: state.items,
                  addingDrugId: _addingDrugId,
                  onAddToCart: _addToCart,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrugSearchResults extends StatelessWidget {
  final List<Drug> drugs;
  final int? addingDrugId;
  final Future<void> Function(Drug) onAddToCart;

  const _DrugSearchResults({
    required this.drugs,
    this.addingDrugId,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 300),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.only(top: DesignTokens.space2),
        itemCount: drugs.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Theme.of(context).dividerColor),
        itemBuilder: (_, i) {
          final drug = drugs[i];
          final adding = addingDrugId == drug.id;

          // Determine stock status
          final availableQty = drug.availableQty ?? 0;
          final isOutOfStock = availableQty <= 0;
          final isLowStock = availableQty > 0 && availableQty <= 10;

          return _DrugSearchResultTile(
            drug: drug,
            adding: adding,
            isOutOfStock: isOutOfStock,
            isLowStock: isLowStock,
            availableQty: availableQty,
            onTap: adding ? null : () => onAddToCart(drug),
          );
        },
      ),
    );
  }
}

class _DrugSearchResultTile extends StatelessWidget {
  final Drug drug;
  final bool adding;
  final bool isOutOfStock;
  final bool isLowStock;
  final int availableQty;
  final VoidCallback? onTap;

  const _DrugSearchResultTile({
    required this.drug,
    required this.adding,
    required this.isOutOfStock,
    required this.isLowStock,
    required this.availableQty,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    if (isOutOfStock) {
      statusColor = AppColors.errorCoral;
      statusIcon = LucideIcons.xCircle;
      statusLabel = l10n.statusOutOfStock;
    } else if (isLowStock) {
      statusColor = AppColors.warningAmber;
      statusIcon = LucideIcons.alertTriangle;
      statusLabel = l10n.statusLowStock(availableQty);
    } else {
      statusColor = AppColors.successGreen;
      statusIcon = LucideIcons.checkCircle2;
      statusLabel = l10n.statusAvailable(availableQty);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: DesignTokens.space2,
          horizontal: DesignTokens.space1,
        ),
        child: Row(
          children: [
            // Drug icon with category color
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.electricTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              child: Icon(
                LucideIcons.pill,
                size: DesignTokens.iconLg,
                color: AppColors.electricTeal,
              ),
            ),
            SizedBox(width: DesignTokens.space3),
            // Drug info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          drug.nameAr,
                          style: TextStyle(
                            fontWeight: DesignTokens.weightBold,
                            fontSize: 15,
                            color: isOutOfStock
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Stock status chip
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: DesignTokens.space2,
                          vertical: DesignTokens.space1,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.chipRadius,
                          ),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 12, color: statusColor),
                            SizedBox(width: DesignTokens.space1),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: DesignTokens.weightSemiBold,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: DesignTokens.space1),
                  if (drug.nameEn != null && drug.nameEn!.isNotEmpty)
                    Text(
                      drug.nameEn!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (drug.barcodes.isNotEmpty) ...[
                    SizedBox(height: DesignTokens.space1),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.barcode,
                          size: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: DesignTokens.space1),
                        Expanded(
                          child: Text(
                            drug.barcodes.join(' · '),
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontFamily: DesignTokens.fontFamilyMono,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: DesignTokens.space1),
                  Row(
                    children: [
                      Text(
                        formatCents(drug.priceCents),
                        style: TextStyle(
                          fontWeight: DesignTokens.weightExtraBold,
                          fontSize: 16,
                          fontFamily: DesignTokens.fontFamilyMono,
                          color: AppColors.electricTeal,
                        ),
                      ),
                      SizedBox(width: DesignTokens.space3),
                      if (drug.company != null)
                        Text(
                          drug.company!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Add button / loading
            if (adding)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.electricTeal),
                ),
              )
            else if (isOutOfStock)
              Icon(
                LucideIcons.lock,
                size: DesignTokens.iconLg,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
            else
              Icon(
                LucideIcons.plusCircle,
                size: DesignTokens.iconXl,
                color: AppColors.electricTeal,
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
          margin: EdgeInsets.symmetric(horizontal: DesignTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.all(DesignTokens.cardPadding),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.shoppingBag,
                      size: DesignTokens.iconMd,
                      color: AppColors.electricTeal,
                    ),
                    SizedBox(width: DesignTokens.space2),
                    Text(
                      l10n.cartTitle,
                      style: TextStyle(
                        fontWeight: DesignTokens.weightBold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    if (cart.items.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: DesignTokens.space2,
                          vertical: DesignTokens.space1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.electricTeal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.chipRadius,
                          ),
                        ),
                        child: Text(
                          cart.items.length == 1
                              ? l10n.cartItemCountOne(cart.items.length)
                              : l10n.cartItemCountOther(cart.items.length),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: DesignTokens.weightSemiBold,
                            color: AppColors.electricTeal,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (cart.items.isEmpty)
                Expanded(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: LucideIcons.shoppingBag,
                      title: 'السلة فارغة',
                      message: 'ابحث عن المنتجات وأضفها للسلة لبدء البيع',
                      iconSize: 48,
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: DesignTokens.space2,
                    ),
                    itemCount: cart.items.length,
                    itemBuilder: (_, i) => _AnimatedCartItem(
                      key: ValueKey(
                        '${cart.items[i].drugId}-${cart.items[i].batchId}',
                      ),
                      index: i,
                      item: cart.items[i],
                      isSelected: i == selectedIndex,
                      onSelect: () => onSelect(i),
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
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedCartItem extends StatefulWidget {
  final int index;
  final CartItem item;
  final bool isSelected;
  final VoidCallback onSelect;
  final ValueChanged<int> onQtyChanged;
  final VoidCallback onRemove;

  const _AnimatedCartItem({
    super.key,
    required this.index,
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.onQtyChanged,
    required this.onRemove,
  });

  @override
  State<_AnimatedCartItem> createState() => _AnimatedCartItemState();
}

class _AnimatedCartItemState extends State<_AnimatedCartItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(_AnimatedCartItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.qty != oldWidget.item.qty) {
      // Do not restart animation on quantity edits; only on add/remove.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: _CartItemTile(
          item: widget.item,
          isSelected: widget.isSelected,
          onSelect: widget.onSelect,
          onQtyChanged: widget.onQtyChanged,
          onRemove: widget.onRemove,
        ),
      ),
    );
  }
}

class _CartItemTile extends StatefulWidget {
  final CartItem item;
  final bool isSelected;
  final VoidCallback onSelect;
  final ValueChanged<int> onQtyChanged;
  final VoidCallback onRemove;

  const _CartItemTile({
    required this.item,
    required this.isSelected,
    required this.onSelect,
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

  void _incrementQty() {
    widget.onQtyChanged(widget.item.qty + 1);
  }

  void _decrementQty() {
    if (widget.item.qty > 1) {
      widget.onQtyChanged(widget.item.qty - 1);
    } else {
      widget.onRemove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: EdgeInsets.only(bottom: DesignTokens.space2),
      decoration: BoxDecoration(
        color: widget.isSelected
            ? AppColors.electricTeal.withValues(alpha: 0.08)
            : (isDark ? AppColors.darkCard : AppColors.pureWhite),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(
          color: widget.isSelected
              ? AppColors.electricTeal
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          width: widget.isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: widget.onSelect,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Padding(
          padding: EdgeInsets.all(DesignTokens.space3),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final indicator = widget.isSelected
                  ? Icon(
                      LucideIcons.checkCircle2,
                      size: DesignTokens.iconMd,
                      color: AppColors.electricTeal,
                    )
                  : SizedBox(width: DesignTokens.iconMd);
              final drugInfo = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.item.drugNameAr,
                    style: TextStyle(
                      fontWeight: DesignTokens.weightBold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: DesignTokens.space1),
                  Wrap(
                    spacing: DesignTokens.space3,
                    runSpacing: DesignTokens.space1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${widget.item.qty} × ${formatCents(widget.item.unitPriceCents)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontFamily: DesignTokens.fontFamilyMono,
                        ),
                      ),
                      Text(
                        '= ${formatCents(widget.item.lineTotal)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: DesignTokens.weightSemiBold,
                          color: AppColors.electricTeal,
                          fontFamily: DesignTokens.fontFamilyMono,
                        ),
                      ),
                      if (widget.item.batchExpiry.isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: DesignTokens.space2,
                            vertical: DesignTokens.space1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warningAmber.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(
                              DesignTokens.chipRadius,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.calendar,
                                size: 10,
                                color: AppColors.warningAmber,
                              ),
                              SizedBox(width: DesignTokens.space1),
                              Text(
                                widget.item.batchExpiry,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: DesignTokens.weightMedium,
                                  color: AppColors.warningAmber,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              );
              final quantityStepper = Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.cloudWhite,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(LucideIcons.minus, size: DesignTokens.iconSm),
                      onPressed: _decrementQty,
                      tooltip: l10n.decrease,
                      padding: EdgeInsets.all(DesignTokens.space1),
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                    SizedBox(
                      width: 50,
                      child: TextField(
                        controller: _qtyController,
                        focusNode: _qtyFocusNode,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: DesignTokens.space1,
                          ),
                        ),
                        style: TextStyle(
                          fontWeight: DesignTokens.weightBold,
                          fontSize: 14,
                          fontFamily: DesignTokens.fontFamilyMono,
                        ),
                        onChanged: (v) {
                          final qty = int.tryParse(v);
                          if (qty != null && qty > 0) {
                            widget.onQtyChanged(qty);
                          }
                        },
                        onSubmitted: (_) => _qtyFocusNode.unfocus(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(LucideIcons.plus, size: DesignTokens.iconSm),
                      onPressed: _incrementQty,
                      tooltip: l10n.increase,
                      padding: EdgeInsets.all(DesignTokens.space1),
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  ],
                ),
              );
              final removeButton = IconButton(
                icon: Icon(
                  LucideIcons.trash2,
                  size: DesignTokens.iconMd,
                  color: AppColors.errorCoral,
                ),
                onPressed: widget.onRemove,
                tooltip: l10n.delete,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.errorCoral.withValues(alpha: 0.1),
                  foregroundColor: AppColors.errorCoral,
                ),
              );

              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        indicator,
                        SizedBox(width: DesignTokens.space2),
                        Expanded(child: drugInfo),
                      ],
                    ),
                    SizedBox(height: DesignTokens.space2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        quantityStepper,
                        SizedBox(width: DesignTokens.space2),
                        removeButton,
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  indicator,
                  SizedBox(width: DesignTokens.space2),
                  Expanded(child: drugInfo),
                  quantityStepper,
                  SizedBox(width: DesignTokens.space2),
                  removeButton,
                ],
              );
            },
          ),
        ),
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

  bool _isMixedPaymentValid(CartState cart) {
    if (cart.paymentMethod != 'mixed') return true;
    return cart.amountPaidCents > 0 && cart.amountPaidCents < cart.total;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        final isMixedValid = _isMixedPaymentValid(cart);
        final canPay = _canPayFor(cart);

        return Padding(
          padding: EdgeInsets.all(DesignTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Totals Card
              Card(
                child: Padding(
                  padding: EdgeInsets.all(DesignTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.totals,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: DesignTokens.weightBold,
                        ),
                      ),
                      SizedBox(height: DesignTokens.space3),
                      _MoneyRow(l10n.subtotal, formatCents(cart.subtotal)),
                      _MoneyRow(
                        l10n.discountLabel,
                        '-${formatCents(cart.effectiveDiscount)}',
                        color: AppColors.errorCoral,
                      ),
                      Divider(height: DesignTokens.space4, thickness: 1),
                      _MoneyRow(
                        l10n.totalLabel,
                        formatCents(cart.total),
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space4),

              // Discount
              Text(
                l10n.generalDiscount,
                style: TextStyle(
                  fontWeight: DesignTokens.weightBold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: DesignTokens.space2),
              TextField(
                controller: discountController,
                decoration: InputDecoration(
                  labelText: l10n.discountLabel,
                  prefixIcon: Icon(
                    LucideIcons.percent,
                    size: DesignTokens.iconMd,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      DesignTokens.inputRadius,
                    ),
                  ),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onChanged: onSetGlobalDiscount,
              ),
              SizedBox(height: DesignTokens.space4),

              // Payment Method
              Text(
                l10n.paymentMethod,
                style: TextStyle(
                  fontWeight: DesignTokens.weightBold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: DesignTokens.space2),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'cash',
                    label: Text(l10n.cash),
                    icon: Icon(LucideIcons.coins, size: DesignTokens.iconSm),
                  ),
                  ButtonSegment(
                    value: 'card',
                    label: Text(l10n.cardPayment),
                    icon: Icon(
                      LucideIcons.creditCard,
                      size: DesignTokens.iconSm,
                    ),
                  ),
                  ButtonSegment(
                    value: 'mixed',
                    label: Text(l10n.mixedPayment),
                    icon: Icon(LucideIcons.wallet, size: DesignTokens.iconSm),
                  ),
                ],
                selected: {cart.paymentMethod},
                onSelectionChanged: (s) =>
                    context.read<CartCubit>().setPaymentMethod(s.first),
                style: ButtonStyle(
                  padding: WidgetStateProperty.all(
                    EdgeInsets.symmetric(
                      horizontal: DesignTokens.space3,
                      vertical: DesignTokens.space2,
                    ),
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space3),

              // Amount Paid / Change
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: cart.paymentMethod != 'card'
                    ? Column(
                        key: ValueKey('cash_${cart.paymentMethod}'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: amountPaidController,
                            focusNode: amountFocusNode,
                            decoration: InputDecoration(
                              labelText: cart.paymentMethod == 'mixed'
                                  ? 'المبلغ النقدي (والباقي بطاقة)'
                                  : l10n.amountPaidLabel,
                              prefixIcon: Icon(
                                LucideIcons.dollarSign,
                                size: DesignTokens.iconMd,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  DesignTokens.inputRadius,
                                ),
                              ),
                              errorText:
                                  cart.paymentMethod == 'mixed' && !isMixedValid
                                  ? 'يجب أن يكون المبلغ النقدي أكبر من صفر وأقل من الإجمالي'
                                  : null,
                            ),
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: onSetAmountPaid,
                          ),
                          SizedBox(height: DesignTokens.space2),
                          if (cart.paymentMethod == 'mixed')
                            _MoneyRow(
                              l10n.cardPayment,
                              formatCents(cart.total - cart.amountPaidCents),
                              color: isMixedValid ? null : AppColors.errorCoral,
                            )
                          else
                            _MoneyRow(
                              l10n.changeLabel,
                              formatCents(cart.change),
                              color: cart.change < 0
                                  ? AppColors.errorCoral
                                  : AppColors.successGreen,
                            ),
                        ],
                      )
                    : _MoneyRow(
                        key: const ValueKey('card'),
                        l10n.cardPayment,
                        formatCents(cart.total),
                        color: AppColors.electricTeal,
                      ),
              ),
              SizedBox(height: DesignTokens.space4),

              // Pay Button
              FilledButton.icon(
                onPressed: canPay ? onPay : null,
                icon: Icon(LucideIcons.printer, size: DesignTokens.iconMd),
                label: Text(l10n.payAndPrint),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: DesignTokens.space3),
                  textStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: DesignTokens.weightSemiBold,
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space2),

              // Clear Cart Button
              OutlinedButton.icon(
                onPressed: cart.items.isEmpty ? null : onClear,
                icon: Icon(LucideIcons.rotateCcw, size: DesignTokens.iconMd),
                label: Text(l10n.clearCart),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: DesignTokens.space2),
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

  const _MoneyRow(
    this.label,
    this.value, {
    super.key,
    this.isTotal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: DesignTokens.space1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal
                  ? DesignTokens.weightBold
                  : DesignTokens.weightMedium,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: DesignTokens.weightExtraBold,
              fontSize: isTotal ? 18 : 14,
              color: color,
              fontFamily: isTotal ? DesignTokens.fontFamilyMono : null,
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
        final currentShift = state.currentShift;
        final isShiftOpen = currentShift != null;
        final shiftStartTime = currentShift?['opened_at'] as String?;

        if (!isShiftOpen) {
          return Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(
              horizontal: DesignTokens.screenPadding,
              vertical: DesignTokens.space2,
            ),
            padding: EdgeInsets.all(DesignTokens.space3),
            decoration: BoxDecoration(
              color: AppColors.errorCoral.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(
                color: AppColors.errorCoral.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.lock,
                  size: DesignTokens.iconMd,
                  color: AppColors.errorCoral,
                ),
                SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: Text(
                    l10n.noOpenShiftMessage,
                    style: TextStyle(
                      color: AppColors.errorCoral,
                      fontWeight: DesignTokens.weightSemiBold,
                    ),
                  ),
                ),
                if (onOpenCashbox != null)
                  TextButton(
                    onPressed: onOpenCashbox,
                    child: Text(l10n.openCashbox),
                  ),
              ],
            ),
          );
        }

        return Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: DesignTokens.screenPadding,
            vertical: DesignTokens.space2,
          ),
          padding: EdgeInsets.all(DesignTokens.space3),
          decoration: BoxDecoration(
            color: AppColors.successGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            border: Border.all(
              color: AppColors.successGreen.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.successGreen,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: DesignTokens.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l10n.shiftOpen} — ${_formatDisplayTime(shiftStartTime ?? '')}',
                      style: TextStyle(
                        color: AppColors.successGreen,
                        fontWeight: DesignTokens.weightSemiBold,
                      ),
                    ),
                    if (shiftStartTime != null)
                      Text(
                        '${l10n.since} ${_formatDisplayTime(shiftStartTime)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.successGreen.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
              if (onOpenCashbox != null)
                TextButton(
                  onPressed: onOpenCashbox,
                  child: Text(l10n.openCashbox),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatDisplayTime(String iso) {
    if (iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso);
      final hour = dt.hour;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'م' : 'ص';
      final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$displayHour:$minute $period';
    } catch (_) {
      return '';
    }
  }
}
