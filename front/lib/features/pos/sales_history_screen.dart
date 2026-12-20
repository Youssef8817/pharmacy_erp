import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/invoices/invoice_labels.dart';
import 'package:front/features/pos/cubit/sales_history_cubit.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final _searchController = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesHistoryCubit(sl<SaleRepository>())..load(),
      child: _SalesHistoryBody(
        searchController: _searchController,
        fromController: _fromController,
        toController: _toController,
      ),
    );
  }
}

class _SalesHistoryBody extends StatefulWidget {
  final TextEditingController searchController;
  final TextEditingController fromController;
  final TextEditingController toController;

  const _SalesHistoryBody({
    required this.searchController,
    required this.fromController,
    required this.toController,
  });

  @override
  State<_SalesHistoryBody> createState() => _SalesHistoryBodyState();
}

class _SalesHistoryBodyState extends State<_SalesHistoryBody> {
  String? _selectedPayment;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(() => setState(() {}));
    widget.fromController.addListener(() => setState(() {}));
    widget.toController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _applyFilters(BuildContext context) {
    context.read<SalesHistoryCubit>().load(
      query: widget.searchController.text.trim(),
      from: widget.fromController.text.trim().isEmpty
          ? null
          : widget.fromController.text.trim(),
      to: widget.toController.text.trim().isEmpty
          ? null
          : widget.toController.text.trim(),
      paymentMethod: _selectedPayment,
    );
  }

  void _clearFilters(BuildContext context) {
    widget.searchController.clear();
    widget.fromController.clear();
    widget.toController.clear();
    setState(() => _selectedPayment = null);
    context.read<SalesHistoryCubit>().load();
  }

  Future<void> _pickDate(BuildContext context, TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      locale: AppLocalizations.of(context).localeName == 'ar'
          ? const Locale('ar')
          : null,
    );
    if (picked != null && context.mounted) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.salesHistoryTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(LucideIcons.refreshCw),
            onPressed: () => _applyFilters(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _FiltersBar(
            l10n: l10n,
            searchController: widget.searchController,
            fromController: widget.fromController,
            toController: widget.toController,
            selectedPayment: _selectedPayment,
            onPaymentChanged: (v) => setState(() => _selectedPayment = v),
            onPickFrom: () => _pickDate(context, widget.fromController),
            onPickTo: () => _pickDate(context, widget.toController),
            onApply: () => _applyFilters(context),
            onClear: () => _clearFilters(context),
          ),
          Expanded(
            child: BlocBuilder<SalesHistoryCubit, SalesHistoryState>(
              builder: (context, state) {
                if (state.status == SalesHistoryStatus.loading &&
                    state.sales.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == SalesHistoryStatus.error &&
                    state.sales.isEmpty) {
                  return ErrorState.generic(
                    message: state.error ?? l10n.salesHistoryLoadError,
                    onRetry: () => _applyFilters(context),
                  );
                }
                if (state.sales.isEmpty) {
                  return EmptyState.noData(
                    title: l10n.noSales,
                    message: l10n.noSalesMessage,
                    actionLabel: l10n.newSale,
                    onAction: () => context.go('/pos'),
                  );
                }

                return Column(
                  children: [
                    if (state.error != null)
                      Container(
                        width: double.infinity,
                        color: AppColors.errorCoral.withValues(alpha: 0.1),
                        padding: const EdgeInsets.all(DesignTokens.space3),
                        child: Text(
                          state.error!,
                          style: const TextStyle(
                            color: AppColors.errorCoral,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.screenPadding,
                        vertical: DesignTokens.space2,
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.salesHistoryShowing(
                              state.sales.length,
                              state.total ?? state.sales.length,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          if (state.hasFilters)
                            TextButton.icon(
                              onPressed: () => _clearFilters(context),
                              icon: const Icon(
                                LucideIcons.xCircle,
                                size: DesignTokens.iconSm,
                              ),
                              label: Text(l10n.clearFilters),
                            ),
                          if (state.hasMore)
                            TextButton(
                              onPressed: state.isLoadingMore
                                  ? null
                                  : () => context
                                      .read<SalesHistoryCubit>()
                                      .loadMore(),
                              child: Text(l10n.invoiceLoadMore),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: state.sales.length + 1,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          if (index == state.sales.length) {
                            if (state.isLoadingMore) {
                              return const Padding(
                                padding: EdgeInsets.all(
                                  DesignTokens.space4,
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (!state.hasMore) {
                              return Padding(
                                padding: const EdgeInsets.all(
                                  DesignTokens.space4,
                                ),
                                child: Center(
                                  child: Text(
                                    l10n.invoiceEnd,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }
                          final sale = state.sales[index];
                          return _SalesHistoryListTile(
                            sale: sale,
                            onTap: () =>
                                context.go('/invoices/${sale.id}'),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/pos'),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.newSale),
      ),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  final AppLocalizations l10n;
  final TextEditingController searchController;
  final TextEditingController fromController;
  final TextEditingController toController;
  final String? selectedPayment;
  final ValueChanged<String?> onPaymentChanged;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onApply;
  final VoidCallback onClear;

  const _FiltersBar({
    required this.l10n,
    required this.searchController,
    required this.fromController,
    required this.toController,
    required this.selectedPayment,
    required this.onPaymentChanged,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onApply,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : AppColors.pureWhite;
    final border = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Container(
      color: surface,
      padding: const EdgeInsets.all(DesignTokens.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.invoiceSearchHint,
                    prefixIcon: const Icon(LucideIcons.search),
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(LucideIcons.x),
                            tooltip: l10n.clear,
                            onPressed: () {
                              searchController.clear();
                            },
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        DesignTokens.inputRadius,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => onApply(),
                ),
              ),
              const SizedBox(width: DesignTokens.space3),
              Expanded(
                child: _DateField(
                  controller: fromController,
                  label: l10n.fromDate,
                  icon: LucideIcons.calendar,
                  onTap: onPickFrom,
                ),
              ),
              const SizedBox(width: DesignTokens.space3),
              Expanded(
                child: _DateField(
                  controller: toController,
                  label: l10n.toDate,
                  icon: LucideIcons.calendar,
                  onTap: onPickTo,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.space3),
          Row(
            children: [
              Expanded(
                child: _PaymentMethodDropdown(
                  l10n: l10n,
                  selected: selectedPayment,
                  onChanged: onPaymentChanged,
                ),
              ),
              const SizedBox(width: DesignTokens.space3),
              FilledButton.icon(
                onPressed: onApply,
                icon: const Icon(
                  LucideIcons.filter,
                  size: DesignTokens.iconSm,
                ),
                label: Text(l10n.applyFilters),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.space3,
                  ),
                ),
              ),
              const SizedBox(width: DesignTokens.space2),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(
                  LucideIcons.refreshCw,
                  size: DesignTokens.iconSm,
                ),
                label: Text(l10n.clearFilters),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: border),
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.space3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DateField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: DesignTokens.iconSm),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(LucideIcons.x, size: DesignTokens.iconSm),
                tooltip: 'مسح',
                onPressed: () {
                  controller.clear();
                },
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: DesignTokens.space2,
          horizontal: DesignTokens.space3,
        ),
      ),
    );
  }
}

class _PaymentMethodDropdown extends StatelessWidget {
  final AppLocalizations l10n;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _PaymentMethodDropdown({
    required this.l10n,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selected,
      decoration: InputDecoration(
        labelText: l10n.invoicePayment,
        prefixIcon: const Icon(
          LucideIcons.creditCard,
          size: DesignTokens.iconSm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: DesignTokens.space2,
          horizontal: DesignTokens.space3,
        ),
      ),
      items: [
        DropdownMenuItem(
          value: 'cash',
          child: Text(l10n.invoiceCash),
        ),
        DropdownMenuItem(
          value: 'card',
          child: Text(l10n.invoiceCard),
        ),
        DropdownMenuItem(
          value: 'mixed',
          child: Text(l10n.mixedPayment),
        ),
      ],
      onChanged: onChanged,
      icon: const Icon(
        LucideIcons.chevronDown,
        size: DesignTokens.iconSm,
      ),
    );
  }
}

class _SalesHistoryListTile extends StatelessWidget {
  final Sale sale;
  final VoidCallback onTap;

  const _SalesHistoryListTile({required this.sale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final returned = sale.status == 'returned';
    final statusColor = returned
        ? AppColors.warningAmber
        : AppColors.successGreen;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: DesignTokens.screenPadding,
        vertical: DesignTokens.space1,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.cardPadding,
            vertical: DesignTokens.space2,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.space2),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    DesignTokens.radiusSm,
                  ),
                ),
                child: Icon(
                  LucideIcons.receipt,
                  color: AppColors.electricTeal,
                  size: DesignTokens.iconMd,
                ),
              ),
              const SizedBox(width: DesignTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#${sale.id}',
                          style: const TextStyle(
                            fontWeight: DesignTokens.weightBold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.space2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.space2,
                            vertical: DesignTokens.space1,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              DesignTokens.chipRadius,
                            ),
                          ),
                          child: Text(
                            invoiceStatusLabel(l10n, sale.status),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: DesignTokens.weightSemiBold,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.space1),
                    Text(
                      '${sale.createdAt ?? '-'} · '
                      '${sale.cashierName ?? l10n.notSpecified} · '
                      '${sale.itemsCount ?? sale.items.length} '
                      '${l10n.invoiceItems}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignTokens.space2),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    sale.total.toStringAsFixed(2),
                    style: const TextStyle(
                      fontWeight: DesignTokens.weightExtraBold,
                      fontFamily: DesignTokens.fontFamilyMono,
                      fontSize: 15,
                      color: AppColors.electricTeal,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space1),
                  Text(
                    invoicePaymentLabel(l10n, sale.paymentMethod),
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: DesignTokens.space2),
              const Icon(
                LucideIcons.chevronRight,
                size: DesignTokens.iconMd,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
