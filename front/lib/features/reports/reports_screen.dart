import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'data/models/report.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _tab = 0;
  final _dateController = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      initialIndex: _tab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير'),
          bottom: TabBar(
            isScrollable: true,
            onTap: (i) => setState(() => _tab = i),
            tabs: const [
              Tab(text: 'مبيعات اليوم'),
              Tab(text: 'نواقص المخزون'),
              Tab(text: 'قرب الانتهاء'),
              Tab(text: 'الأكثر مبيعًا'),
              Tab(text: 'حركة الصنف'),
            ],
          ),
        ),
        body: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (context, state) {
            if (state is ReportsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ReportsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('خطأ: ${state.message}', style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _loadCurrentTab(context),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            } else if (state is ReportsLoaded) {
              return TabBarView(
                children: [
                  _salesSummaryTab(state),
                  _lowStockTab(state),
                  _expiryTab(state),
                  _topSellingTab(state),
                  _movementTab(state),
                ],
              );
            }
            return const Center(child: Text('اختر فترة واضغط Enter لعرض التقرير'));
          },
        ),
      ),
    );
  }

  Widget _salesSummaryTab(ReportsLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _dateController,
            decoration: const InputDecoration(
              labelText: 'الفترة (YYYY-MM)',
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.calendar_today),
            ),
            onSubmitted: (_) => _loadSales(context),
          ),
          const SizedBox(height: 16),
          if (state.salesSummary != null) ...[
            _statCard('إجمالي المبيعات', '${state.salesSummary!.totalSales}'),
            _statCard('الإيرادات الإجمالية', '${state.salesSummary!.totalRevenue.toStringAsFixed(2)}'),
            _statCard('إجمالي الخصم', '${state.salesSummary!.totalDiscount.toStringAsFixed(2)}'),
            _statCard('إجمالي الضريبة', '${state.salesSummary!.totalTax.toStringAsFixed(2)}'),
            _statCard('عدد الأصناف المباعة', '${state.salesSummary!.totalItemsSold}'),
            const SizedBox(height: 16),
            const Text('تفصيل وسائل الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
            ...state.salesSummary!.paymentMethodBreakdown.entries.map(
              (e) => ListTile(title: Text(e.key), trailing: Text('${e.value.toStringAsFixed(2)}')),
            ),
          ] else
            const Center(child: Text('اختر فترة واضغط Enter لعرض التقرير')),
        ],
      ),
    );
  }

  Widget _lowStockTab(ReportsLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('أدوية أقل من حد التنبيه', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (state.lowStock.isEmpty)
            const Center(child: Text('لا توجد نواقص', style: TextStyle(color: Colors.grey)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: state.lowStock.length,
                itemBuilder: (_, i) {
                  final item = state.lowStock[i];
                  return Card(
                    child: ListTile(
                      title: Text(item.drugNameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('المخزون الحالي: ${item.currentStock} · الحد: ${item.threshold}'),
                      trailing: const Icon(Icons.warning, color: Colors.orange),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _expiryTab(ReportsLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('أدوية قريبة من انتهاء الصلاحية (90 يومًا)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (state.expiryReport.isEmpty)
            const Center(child: Text('لا توجد أدوية قريبة من الانتهاء', style: TextStyle(color: Colors.grey)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: state.expiryReport.length,
                itemBuilder: (_, i) {
                  final item = state.expiryReport[i];
                  return Card(
                    child: ListTile(
                      title: Text(item.drugNameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('الدفعة: #${item.batchId} · الكمية: ${item.qty} · انتهاء بعد: ${item.daysUntilExpiry} يومًا'),
                      trailing: Text(item.expiryDate),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _topSellingTab(ReportsLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('الأكثر مبيعًا', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.trending_up, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('بيانات المبيعات تظهر بعد إجراء مبيعات', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _movementTab(ReportsLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('حركة الصنف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (state.itemMovement.isEmpty)
            const Center(child: Text('لا توجد بيانات حركة', style: TextStyle(color: Colors.grey)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: state.itemMovement.length,
                itemBuilder: (_, i) {
                  final item = state.itemMovement[i];
                  return Card(
                    child: ListTile(
                      title: Text(item.drugNameAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('داخل: ${item.qtyIn} · خارج: ${item.qtyOut} · الرصيد: ${item.currentStock}'),
                      trailing: Text('${item.totalRevenue.toStringAsFixed(2)}'),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _loadCurrentTab(BuildContext context) {
    switch (_tab) {
      case 0:
        _loadSales(context);
        break;
      case 1:
        context.read<ReportsCubit>().loadLowStock();
        break;
      case 2:
        context.read<ReportsCubit>().loadExpiryReport();
        break;
      case 3:
        // Top selling - no API yet
        break;
      case 4:
        context.read<ReportsCubit>().loadItemMovement();
        break;
    }
  }

  Future<void> _loadSales(BuildContext context) async {
    final period = _dateController.text.contains('-') ? _dateController.text.substring(0, 7) : 'today';
    await context.read<ReportsCubit>().loadSalesSummary(period: period, startDate: _dateController.text, endDate: _dateController.text);
  }

  Widget _statCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}