import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

class SearchInsightsScreen extends StatefulWidget {
  const SearchInsightsScreen({super.key});

  @override
  State<SearchInsightsScreen> createState() => _SearchInsightsScreenState();
}

class _SearchInsightsScreenState extends State<SearchInsightsScreen> {
  int _days = 30;
  int? _selectedBranchId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesCubit, BranchesState>(
      builder: (context, branchesState) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('رؤى الطلب على البحث'),
            actions: [
              PopupMenuButton<int>(
                initialValue: _days,
                onSelected: (value) {
                  setState(() => _days = value);
                  context.read<PharmaFinderCubit>().getSearchInsights(branchId: _selectedBranchId, days: _days);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 7, child: Text('آخر 7 أيام')),
                  const PopupMenuItem(value: 30, child: Text('آخر 30 يوماً')),
                  const PopupMenuItem(value: 90, child: Text('آخر 90 يوماً')),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.date_range),
                      const SizedBox(width: 8),
                      Text('$_days يوم'),
                    ],
                  ),
                ),
              ),
              if (branchesState.items.isNotEmpty)
                PopupMenuButton<int?>(
                  initialValue: _selectedBranchId,
                  onSelected: (value) {
                    setState(() => _selectedBranchId = value);
                    context.read<PharmaFinderCubit>().getSearchInsights(branchId: _selectedBranchId, days: _days);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<int?>(
                      value: null,
                      child: Text('جميع الفروع'),
                    ),
                    ...branchesState.items.map((b) => PopupMenuItem<int?>(
                      value: b.id,
                      child: Text(b.name),
                    )),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list),
                        const SizedBox(width: 8),
                        Text(_selectedBranchId == null
                            ? 'جميع الفروع'
                            : branchesState.items.firstWhere((b) => b.id == _selectedBranchId).name),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          body: _buildInsightsList(),
        );
      },
    );
  }

  Widget _buildInsightsList() {
    return BlocBuilder<PharmaFinderCubit, PharmaFinderState>(
      builder: (context, state) {
        if (state is PharmaFinderLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is PharmaFinderError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('خطأ: ${state.message}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.read<PharmaFinderCubit>().getSearchInsights(branchId: _selectedBranchId, days: _days),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        } else if (state is SearchInsightsLoaded) {
          return _buildInsightsListContent(context, state.response);
        }
        return const Center(child: Text('اختر فترة وفرع لعرض الرؤى'));
      },
    );
  }

  Widget _buildInsightsListContent(BuildContext context, SearchInsightsResponse response) {
    final insights = response.insights;
    if (insights.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('لا توجد بيانات بحث متاحة'),
            SizedBox(height: 8),
            Text('ستظهر البيانات هنا عند استخدام ميزة البحث'),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Summary Card
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryItem(
                    label: 'إجمالي البحث',
                    value: '${insights.fold<int>(0, (sum, i) => sum + i.searchCount)}',
                    icon: Icons.search,
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    label: 'نسبة النجاح',
                    value: insights.isNotEmpty
                        ? '${(insights.fold<double>(0, (sum, i) => sum + i.successRate) / insights.length).toStringAsFixed(1)}%'
                        : '0%',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    label: 'الاستعلامات الفريدة',
                    value: '${insights.length}',
                    icon: Icons.list,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Insights List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: insights.length,
            itemBuilder: (context, index) {
              final insight = insights[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getSuccessRateColor(insight.successRate).withValues(alpha: 0.1),
                    child: Icon(
                      _getSuccessRateIcon(insight.successRate),
                      color: _getSuccessRateColor(insight.successRate),
                    ),
                  ),
                  title: Text(insight.query),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _MetricChip(
                            label: 'بحث',
                            value: '${insight.searchCount}',
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          _MetricChip(
                            label: 'ناجح',
                            value: '${insight.successfulSearches}',
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          _MetricChip(
                            label: 'النسبة',
                            value: '${insight.successRate.toStringAsFixed(1)}%',
                            color: _getSuccessRateColor(insight.successRate),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: insight.successRate < 50
                      ? Icon(Icons.warning, color: Colors.orange, size: 20)
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getSuccessRateColor(double rate) {
    if (rate >= 80) return Colors.green;
    if (rate >= 50) return Colors.orange;
    return Colors.red;
  }

  IconData _getSuccessRateIcon(double rate) {
    if (rate >= 80) return Icons.check_circle;
    if (rate >= 50) return Icons.warning;
    return Icons.cancel;
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MetricChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}