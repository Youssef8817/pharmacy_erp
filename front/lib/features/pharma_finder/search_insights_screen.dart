import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/pharma_finder/cubit/pharma_finder_cubit.dart';
import 'package:front/features/pharma_finder/cubit/pharma_finder_state.dart';
import 'package:front/l10n/app_localizations.dart';

class SearchInsightsScreen extends StatefulWidget {
  const SearchInsightsScreen({super.key});

  @override
  State<SearchInsightsScreen> createState() => _SearchInsightsScreenState();
}

class _SearchInsightsScreenState extends State<SearchInsightsScreen> {
  final _daysController = TextEditingController(text: '30');
  final _branchIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PharmaFinderCubit>().getSearchInsights();
    });
  }

  @override
  void dispose() {
    _daysController.dispose();
    _branchIdController.dispose();
    super.dispose();
  }

  void _load() {
    final days = int.tryParse(_daysController.text.trim()) ?? 30;
    final branchId = _branchIdController.text.trim().isEmpty
        ? null
        : int.tryParse(_branchIdController.text.trim());
    context.read<PharmaFinderCubit>().getSearchInsights(
      days: days.clamp(1, 365),
      branchId: branchId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchInsightsTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _daysController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.periodDays,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _branchIdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.drugIdLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _load, child: Text(l10n.loadReport)),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<PharmaFinderCubit, PharmaFinderState>(
              builder: (context, state) {
                if (state.status == InsightsStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == InsightsStatus.error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.error ?? l10n.genericError,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _load,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final response = state.response;
                if (response == null || response.insights.isEmpty) {
                  return Center(child: Text(l10n.noInsights));
                }
                return ListView.builder(
                  itemCount: response.insights.length,
                  itemBuilder: (_, i) {
                    final insight = response.insights[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text('${l10n.searchQuery}: ${insight.query}'),
                      subtitle: Text(
                        '${l10n.searchCount}: ${insight.searchCount} · '
                        '${l10n.successfulSearches}: ${insight.successfulSearches}',
                      ),
                      trailing: Text(
                        '${l10n.successRate}: ${insight.successRate.toStringAsFixed(1)}%',
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
