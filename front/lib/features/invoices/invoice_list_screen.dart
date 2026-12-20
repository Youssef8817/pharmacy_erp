import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/invoices/invoice_cubit.dart';
import 'package:front/features/invoices/invoice_labels.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvoiceListCubit(sl<SaleRepository>())..load(),
      child: _InvoiceListBody(searchController: _searchController),
    );
  }
}

class _InvoiceListBody extends StatefulWidget {
  final TextEditingController searchController;

  const _InvoiceListBody({required this.searchController});

  @override
  State<_InvoiceListBody> createState() => _InvoiceListBodyState();
}

class _InvoiceListBodyState extends State<_InvoiceListBody> {
  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invoicesTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: Icon(LucideIcons.refreshCw),
            onPressed: () => context.read<InvoiceListCubit>().load(
                  query: widget.searchController.text.trim(),
                ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(DesignTokens.screenPadding),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.invoiceSearchHint,
                      prefixIcon: Icon(LucideIcons.search),
                      suffixIcon: widget.searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: Icon(LucideIcons.x),
                              tooltip: l10n.clear,
                              onPressed: () {
                                widget.searchController.clear();
                                context.read<InvoiceListCubit>().load();
                              },
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          DesignTokens.inputRadius,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => context.read<InvoiceListCubit>().load(
                          query: widget.searchController.text.trim(),
                        ),
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                FilledButton.icon(
                  onPressed: () => context.read<InvoiceListCubit>().load(
                        query: widget.searchController.text.trim(),
                      ),
                  icon: Icon(LucideIcons.search, size: DesignTokens.iconSm),
                  label: Text(l10n.invoiceSearchAction),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<InvoiceListCubit, InvoiceListState>(
              builder: (context, state) {
                if (state.status == InvoiceListStatus.loading &&
                    state.sales.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == InvoiceListStatus.error &&
                    state.sales.isEmpty) {
                  return ErrorState.generic(
                    message: state.error ?? l10n.invoicesLoadError,
                    onRetry: () => context.read<InvoiceListCubit>().load(
                          query: state.query,
                        ),
                  );
                }
                if (state.sales.isEmpty) {
                  return EmptyState.noData(
                    title: l10n.noInvoices,
                    message: l10n.noInvoicesMessage,
                    actionLabel: l10n.invoiceOpenPos,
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
                          style: TextStyle(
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
                            l10n.invoiceShowing(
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
                          if (state.hasMore)
                            TextButton(
                              onPressed: state.isLoadingMore
                                  ? null
                                  : () => context
                                      .read<InvoiceListCubit>()
                                      .loadMore(),
                              child: Text(l10n.invoiceLoadMore),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: state.sales.length + 1,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          if (index == state.sales.length) {
                            if (state.isLoadingMore) {
                              return const Padding(
                                padding: EdgeInsets.all(DesignTokens.space4),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (!state.hasMore) {
                              return Padding(
                                padding: const EdgeInsets.all(DesignTokens.space4),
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
                          return _InvoiceListTile(
                            sale: sale,
                            onTap: () => context.go('/invoices/${sale.id}'),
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
        icon: const Icon(LucideIcons.shoppingCart),
        label: Text(l10n.navPos),
      ),
    );
  }
}

class _InvoiceListTile extends StatelessWidget {
  final Sale sale;
  final VoidCallback onTap;

  const _InvoiceListTile({required this.sale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final returned = sale.status == 'returned';
    final statusColor = returned ? AppColors.warningAmber : AppColors.successGreen;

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
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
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