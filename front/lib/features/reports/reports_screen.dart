import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/cubit/reports_state.dart';
import 'package:front/l10n/app_localizations.dart';

/// Reports against the real `/v1/reports/*` endpoints. Each tab loads
/// independently; section data is preserved across loads.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _drugIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsCubit>().loadAll();
    });
  }

  @override
  void dispose() {
    _drugIdController.dispose();
    super.dispose();
  }

  Widget _salesList(
    BuildContext context,
    List<Sale> sales,
    AppLocalizations l10n,
  ) {
    if (sales.isEmpty) {
      return Center(child: Text(l10n.noData));
    }
    final revenue = sales.fold(0.0, (sum, s) => sum + s.total);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.receipt_long),
          title: Text('${l10n.totalSalesCount}: ${sales.length}'),
          trailing: Text(
            '${l10n.revenue}: ${revenue.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: sales.length,
            itemBuilder: (_, i) {
              final sale = sales[i];
              return ListTile(
                title: Text('#${sale.id}'),
                subtitle: Text(sale.createdAt ?? ''),
                trailing: Text(sale.total.toStringAsFixed(2)),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reportsTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: l10n.refresh,
              onPressed: () => context.read<ReportsCubit>().loadAll(),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.salesToday),
              Tab(text: l10n.salesThisMonth),
              Tab(text: l10n.lowStockTitle),
              Tab(text: l10n.nearExpiryTitle),
              Tab(text: l10n.topSellingTitle),
              Tab(text: l10n.itemMovementTitle),
            ],
          ),
        ),
        body: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (context, state) {
            if (state.isLoading &&
                state.salesToday.isEmpty &&
                state.salesMonth.isEmpty &&
                state.lowStock.isEmpty &&
                state.nearExpiry.isEmpty &&
                state.topSelling.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                if (state.error != null)
                  Material(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Text(state.error!),
                      trailing: TextButton(
                        onPressed: () => context.read<ReportsCubit>().loadAll(),
                        child: Text(l10n.retry),
                      ),
                    ),
                  ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _salesList(context, state.salesToday, l10n),
                      _salesList(context, state.salesMonth, l10n),
                      state.lowStock.isEmpty
                          ? Center(child: Text(l10n.noData))
                          : ListView(
                              children: [
                                for (final item in state.lowStock)
                                  ListTile(
                                    leading: const Icon(Icons.warning_amber),
                                    title: Text(
                                      '${l10n.drugId}: ${item.drugId}',
                                    ),
                                    trailing: Text('${item.totalQty}'),
                                  ),
                              ],
                            ),
                      state.nearExpiry.isEmpty
                          ? Center(child: Text(l10n.noData))
                          : ListView(
                              children: [
                                for (final batch in state.nearExpiry)
                                  ListTile(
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
                      state.topSelling.isEmpty
                          ? Center(child: Text(l10n.noData))
                          : ListView(
                              children: [
                                for (final item in state.topSelling)
                                  ListTile(
                                    leading: const Icon(Icons.trending_up),
                                    title: Text(
                                      '${l10n.drugId}: ${item.drugId}',
                                    ),
                                    trailing: Text('${item.totalQty}'),
                                  ),
                              ],
                            ),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _drugIdController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: l10n.drugId,
                                      border: const OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () {
                                    final id = int.tryParse(
                                      _drugIdController.text.trim(),
                                    );
                                    if (id != null) {
                                      context
                                          .read<ReportsCubit>()
                                          .loadItemMovement(id);
                                    }
                                  },
                                  child: Text(l10n.loadReport),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: state.movements.isEmpty
                                ? Center(child: Text(l10n.noData))
                                : ListView(
                                    children: [
                                      for (final m in state.movements)
                                        ListTile(
                                          title: Text(
                                            '${l10n.movementType}: ${m.type}',
                                          ),
                                          subtitle: Text(
                                            '${l10n.dateLabel}: ${m.createdAt ?? ''}',
                                          ),
                                          trailing: Text(
                                            '${l10n.qtyChange}: ${m.qtyChange}',
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
