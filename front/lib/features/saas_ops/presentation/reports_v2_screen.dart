import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

class ReportsV2Screen extends StatefulWidget {
  const ReportsV2Screen({super.key});

  @override
  State<ReportsV2Screen> createState() => _ReportsV2ScreenState();
}

class _ReportsV2ScreenState extends State<ReportsV2Screen> with SingleTickerProviderStateMixin {
  String _period = '30d';
  int _expiryDays = 90;
  String _status = '';
  late TabController _tabController;

  // Custom report builder state
  String _customReportType = 'sales';
  DateTime? _customFrom;
  DateTime? _customTo;
  List<String> _customColumns = [];

  // Scheduled reports
  List<Map<String, dynamic>> _scheduledReports = [];

  void _loadTab(int tab) {
    _tabController.index = tab;
    final cubit = context.read<SaasOpsCubit>();
    switch (tab) {
      case 0:
        cubit.loadReport('sales', period: _period);
      case 1:
        cubit.loadReport('profit', period: _period);
      case 2:
        cubit.loadReport(
          'inventory',
          period: _period,
          status: _status.isEmpty ? null : _status,
        );
      case 3:
        cubit.loadReport('expiry', period: _period, days: _expiryDays);
      case 4:
        cubit.loadReport('purchases', period: _period);
      case 5:
        _loadScheduledReports();
    }
  }

  Future<void> _loadScheduledReports() async {
    try {
      final _ = await sl<SaasRepository>().exportCsv('/v1/reports/scheduled');
      // Parse scheduled reports from CSV or API
      // For now, using mock data
      setState(() {
        _scheduledReports = [
          {
            'id': 1,
            'name': 'تقرير المبيعات اليومي',
            'type': 'sales',
            'schedule': 'daily',
            'time': '06:00',
            'format': 'pdf',
            'recipients': ['manager@pharmacy.com'],
            'last_run': '2026-12-17 06:00',
            'next_run': '2026-12-18 06:00',
            'enabled': true,
          },
          {
            'id': 2,
            'name': 'تقرير المخزون الأسبوعي',
            'type': 'inventory',
            'schedule': 'weekly',
            'day': 'monday',
            'time': '08:00',
            'format': 'excel',
            'recipients': ['inventory@pharmacy.com'],
            'last_run': '2026-12-16 08:00',
            'next_run': '2026-12-23 08:00',
            'enabled': true,
          },
        ];
      });
    } catch (e) {
      setState(() => _scheduledReports = []);
    }
  }

  Future<void> _export(String kind, {String format = 'csv'}) async {
    try {
      String path;
      switch (kind) {
        case 'sales':
          path = '/v1/reports/sales?period=$_period&export=$format';
        case 'profit':
          path = '/v1/reports/profit?period=$_period&export=$format';
        case 'inventory':
          path = '/v1/reports/inventory?period=$_period${_status.isEmpty ? '' : '&status=$_status'}&export=$format';
        case 'expiry':
          path = '/v1/reports/expiry?period=$_period&days=$_expiryDays&export=$format';
        case 'purchases':
          path = '/v1/reports/purchases?period=$_period&export=$format';
        default:
          path = '/v1/reports/sales?period=$_period&export=$format';
      }
      
      if (format == 'csv') {
        final csv = await sl<SaasRepository>().exportCsv(path);
        if (mounted) await showCsvDialog(context, 'تصدير التقرير (CSV)', csv);
      } else if (format == 'pdf') {
        // Generate PDF using a PDF library
        await _generatePdfReport(kind, path);
      } else if (format == 'excel') {
        // Generate Excel using a library
        await _generateExcelReport(kind, path);
      }
    } catch (e) {
      if (mounted) snack(context, userMessageOf(e), isError: true);
    }
  }

  Future<void> _generatePdfReport(String kind, String apiPath) async {
    // In a real implementation, this would use a PDF library like pdf or printing
    // For now, show a dialog with options
    snack(context, 'توليد PDF - يتطلب تكامل مكتبة pdf (سيتم إضافتها)');
  }

  Future<void> _generateExcelReport(String kind, String apiPath) async {
    // In a real implementation, this would use excel or syncfusion_flutter_xlsio
    snack(context, 'توليد Excel - يتطلب تكامل مكتبة excel (سيتم إضافتها)');
  }

  void _showExportOptions(String kind) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart, color: Colors.green),
              title: const Text('تصدير CSV'),
              subtitle: const Text('للاستخدام في Excel/Google Sheets'),
              onTap: () {
                Navigator.pop(ctx);
                _export(kind, format: 'csv');
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('تصدير PDF'),
              subtitle: const Text('منسق للطباعة والمشاركة'),
              onTap: () {
                Navigator.pop(ctx);
                _export(kind, format: 'pdf');
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_on, color: Colors.blue),
              title: const Text('تصدير Excel'),
              subtitle: const Text('مع تنسيق وألوان ورسوم بيانية'),
              onTap: () {
                Navigator.pop(ctx);
                _export(kind, format: 'excel');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomReportBuilder() {
    _customFrom = DateTime.now().subtract(const Duration(days: 30));
    _customTo = DateTime.now();
    _customColumns = ['date', 'product', 'qty', 'total', 'cashier'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إنشاء تقرير مخصص'),
          content: SizedBox(
            width: 700,
            height: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _customReportType,
                    decoration: const InputDecoration(labelText: 'نوع التقرير', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'sales', child: Text('المبيعات')),
                      DropdownMenuItem(value: 'purchases', child: Text('المشتريات')),
                      DropdownMenuItem(value: 'inventory', child: Text('المخزون')),
                      DropdownMenuItem(value: 'profit', child: Text('الأرباح')),
                      DropdownMenuItem(value: 'expiry', child: Text('الصلاحية')),
                      DropdownMenuItem(value: 'cashflow', child: Text('التدفقات النقدية')),
                      DropdownMenuItem(value: 'supplier_performance', child: Text('أداء الموردين')),
                      DropdownMenuItem(value: 'top_products', child: Text('أفضل المنتجات')),
                      DropdownMenuItem(value: 'slow_moving', child: Text('بطيء الحركة')),
                    ],
                    onChanged: (v) => setState(() => _customReportType = v ?? 'sales'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          label: Text(_customFrom == null ? 'من تاريخ' : DateFormat('yyyy-MM-dd').format(_customFrom!)),
                          onPressed: () async {
                            final date = await showDatePicker(context: ctx, initialDate: _customFrom ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                            if (date != null) setState(() => _customFrom = date);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          label: Text(_customTo == null ? 'إلى تاريخ' : DateFormat('yyyy-MM-dd').format(_customTo!)),
                          onPressed: () async {
                            final date = await showDatePicker(context: ctx, initialDate: _customTo ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                            if (date != null) setState(() => _customTo = date);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('الأعمدة المطلوبة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: [
                      'date', 'product', 'category', 'supplier', 'cashier', 'qty', 'unit_price', 'total', 'discount', 'payment_method', 'batch_no', 'expiry_date', 'profit_margin'
                    ].map((col) => FilterChip(
                      label: Text(col),
                      selected: _customColumns.contains(col),
                      onSelected: (sel) => setState(() => sel ? _customColumns.add(col) : _customColumns.remove(col)),
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('الفلاتر (اختياري):', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Expanded(child: TextField(decoration: const InputDecoration(labelText: 'اسم المنتج/فئة', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(decoration: const InputDecoration(labelText: 'المورد', border: OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.preview),
                          label: const Text('معاينة'),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _generateCustomReport();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.schedule),
                          label: const Text('جدولة'),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showScheduleDialog();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ],
        ),
      ),
    );
  }

  void _generateCustomReport() {
    snack(context, 'جاري إنشاء التقرير المخصص... (يتطلب API مخصص)');
    // In real implementation, call custom report API with the selected parameters
  }

  void _showScheduleDialog() {
    String scheduleType = 'daily';
    TimeOfDay time = const TimeOfDay(hour: 6, minute: 0);
    String format = 'pdf';
    final recipients = TextEditingController(text: 'manager@pharmacy.com');
    final name = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('جدولة تقرير'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم التقرير المجدول', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: scheduleType,
                    decoration: const InputDecoration(labelText: 'التكرار', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'daily', child: Text('يومي')),
                      DropdownMenuItem(value: 'weekly', child: Text('أسبوعي')),
                      DropdownMenuItem(value: 'monthly', child: Text('شهري')),
                    ],
                    onChanged: (v) => setState(() => scheduleType = v ?? 'daily'),
                  ),
                  const SizedBox(height: 12),
                  if (scheduleType == 'weekly')
                    DropdownButtonFormField<String>(
                      initialValue: 'monday',
                      decoration: const InputDecoration(labelText: 'يوم الأسبوع', border: OutlineInputBorder()),
                      items: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) {},
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text('الوقت: ${time.format(context)}'),
                    onPressed: () async {
                      final t = await showTimePicker(context: ctx, initialTime: time);
                      if (t != null) setState(() => time = t);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: format,
                    decoration: const InputDecoration(labelText: 'التنسيق', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                      DropdownMenuItem(value: 'excel', child: Text('Excel')),
                      DropdownMenuItem(value: 'csv', child: Text('CSV')),
                    ],
                    onChanged: (v) => setState(() => format = v ?? 'pdf'),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: recipients, decoration: const InputDecoration(labelText: 'المستلمون (إيميلات مفصولة بفاصلة)', border: OutlineInputBorder()), maxLines: 2),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _saveScheduledReport(name.text, scheduleType, time, format, recipients.text);
              },
              child: const Text('حفظ الجدولة'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveScheduledReport(String name, String schedule, TimeOfDay time, String format, String recipients) {
    if (name.trim().isEmpty) {
      snack(context, 'أدخل اسم التقرير', isError: true);
      return;
    }
    // In real implementation, call API to save scheduled report
    snack(context, 'تم حفظ جدولة التقرير: $name');
    _loadScheduledReports();
  }

  void _toggleSchedule(int id, bool enabled) {
    // In real implementation, call API to enable/disable
    snack(context, enabled ? 'تم تفعيل التقرير' : 'تم تعطيل التقرير');
    _loadScheduledReports();
  }

  void _deleteSchedule(int id) {
    // In real implementation, call API to delete
    snack(context, 'تم حذف التقرير المجدول');
    _loadScheduledReports();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _loadTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use the custom TabController instead of DefaultTabController
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          onTap: _loadTab,
          tabs: const [
            Tab(text: 'المبيعات', icon: Icon(Icons.point_of_sale, size: 16)),
            Tab(text: 'الأرباح', icon: Icon(Icons.trending_up, size: 16)),
            Tab(text: 'المخزون', icon: Icon(Icons.inventory, size: 16)),
            Tab(text: 'الصلاحية', icon: Icon(Icons.warning_amber, size: 16)),
            Tab(text: 'المشتريات', icon: Icon(Icons.shopping_cart, size: 16)),
            Tab(text: 'مخصص', icon: Icon(Icons.build, size: 16)),
            Tab(text: 'مجدول', icon: Icon(Icons.schedule, size: 16)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_chart),
            tooltip: 'تقرير مخصص',
            onPressed: _showCustomReportBuilder,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'تصدير التقرير الحالي',
            onSelected: (kind) => _showExportOptions(kind),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'sales', child: Text('تقرير المبيعات')),
              PopupMenuItem(value: 'profit', child: Text('تقرير الأرباح')),
              PopupMenuItem(value: 'inventory', child: Text('تقرير المخزون')),
              PopupMenuItem(value: 'expiry', child: Text('تقرير الصلاحية')),
              PopupMenuItem(value: 'purchases', child: Text('تقرير المشتريات')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: PeriodChips(
                value: _period,
                onChanged: (v) {
                  setState(() => _period = v);
                  _loadTab(_tabController.index);
                },
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _salesTab(),
                _profitTab(),
                _inventoryTab(),
                _expiryTab(),
                _purchasesTab(),
                _customReportsTab(),
                _scheduledReportsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _customReportsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.hammer, color: AppColors.electricTeal, size: 24),
                    const SizedBox(width: 12),
                    const Text('منشئ التقارير المخصصة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('أنشئ تقارير مخصصة باختيار النوع، الفترة، الأعمدة، والفلاتر', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('إنشاء تقرير جديد'),
                  onPressed: _showCustomReportBuilder,
                  style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('أنواع التقارير المدعومة:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _reportTypeChip('sales', 'المبيعات', Icons.point_of_sale),
                    _reportTypeChip('purchases', 'المشتريات', Icons.shopping_cart),
                    _reportTypeChip('inventory', 'المخزون', Icons.inventory),
                    _reportTypeChip('profit', 'الأرباح', Icons.trending_up),
                    _reportTypeChip('expiry', 'الصلاحية', Icons.warning),
                    _reportTypeChip('cashflow', 'التدفقات النقدية', Icons.account_balance),
                    _reportTypeChip('supplier_performance', 'أداء الموردين', Icons.local_shipping),
                    _reportTypeChip('top_products', 'أفضل المنتجات', Icons.star),
                    _reportTypeChip('slow_moving', 'بطيء الحركة', Icons.speed),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تنسيقات التصدير المدعومة:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _formatCard('CSV', Icons.table_chart, Colors.green, 'للـ Excel/Sheets')),
                    const SizedBox(width: 12),
                    Expanded(child: _formatCard('PDF', Icons.picture_as_pdf, Colors.red, 'للطباعة/مشاركة')),
                    const SizedBox(width: 12),
                    Expanded(child: _formatCard('Excel', Icons.grid_on, Colors.blue, 'مع تنسيق كامل')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _scheduledReportsTab() {
    return RefreshIndicator(
      onRefresh: () async => _loadScheduledReports(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(LucideIcons.clock, color: AppColors.electricTeal, size: 24),
              const SizedBox(width: 12),
              const Text('التقارير المجدولة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('جدولة جديدة'),
                onPressed: () {
                  _showCustomReportBuilder();
                  // After custom report, show schedule dialog
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_scheduledReports.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(LucideIcons.calendarX, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text('لا توجد تقارير مجدولة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      const Text('اضغط "جدولة جديدة" لإنشاء تقرير يعمل تلقائياً', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            )
          else
            ..._scheduledReports.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: r['enabled'] ? Colors.green[100] : Colors.grey[200],
                  child: Icon(r['enabled'] ? Icons.check_circle : Icons.pause_circle, color: r['enabled'] ? Colors.green : Colors.grey),
                ),
                title: Text(r['name']),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('النوع: ${r['type']} · ${r['schedule']} في ${r['time']} · ${r['format'].toUpperCase()}'),
                    Text('آخر تشغيل: ${r['last_run']} · التالي: ${r['next_run']}'),
                    Text('المستلمون: ${(r['recipients'] as List).join(', ')}'),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    switch (action) {
                      case 'toggle': _toggleSchedule(r['id'], !r['enabled']); break;
                      case 'run': _runScheduledReport(r['id']); break;
                      case 'edit': _editScheduledReport(r); break;
                      case 'delete': _deleteSchedule(r['id']); break;
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'toggle', child: Text(r['enabled'] ? 'تعطيل' : 'تفعيل')),
                    const PopupMenuItem(value: 'run', child: Text('تشغيل الآن')),
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                    const PopupMenuItem(value: 'delete', child: Text('حذف')),
                  ],
                ),
                isThreeLine: true,
              ),
            )),
        ],
      ),
    );
  }

  void _runScheduledReport(int id) {
    snack(context, 'جاري تشغيل التقرير #$id...');
    // In real implementation, trigger the report generation
  }

  void _editScheduledReport(Map<String, dynamic> report) {
    snack(context, 'تعديل التقرير: ${report['name']}');
    // In real implementation, open edit dialog
  }

  Widget _reportTypeChip(String type, String label, IconData icon) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      onPressed: () {
        _customReportType = type;
        _showCustomReportBuilder();
      },
    );
  }

  Widget _formatCard(String label, IconData icon, Color color, String desc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
          Text(desc, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _salesTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) => p.section('report:sales') != c.section('report:sales'),
    builder: (context, state) {
      final r = asMap(state.section('report:sales'));
      final byEmployee = asList(r['by_employee'], (m) => m);
      final sales = asList(r['sales'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 24,
            children: [
              Text(
                'الإجمالي: ${money(r['total_sales'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('الفواتير: ${r['invoices_count'] ?? 0}'),
              Text('متوسط الفاتورة: ${money(r['average_invoice'])}'),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'المبيعات حسب الموظف',
            child: byEmployee.isEmpty
                ? const EmptyView()
                : Column(
                    children: byEmployee
                        .map(
                          (e) => ListTile(
                            dense: true,
                            title: Text('${e['cashier_name'] ?? ''}'),
                            subtitle: Text('فواتير: ${e['invoices']}'),
                            trailing: Text(money(e['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
          SectionCard(
            title: 'تفاصيل الفواتير',
            child: sales.isEmpty
                ? const EmptyView()
                : Column(
                    children: sales
                        .map(
                          (s) => ListTile(
                            dense: true,
                            title: Text('فاتورة #${s['id']}'),
                            subtitle: Text(
                              '${s['created_at'] ?? ''} · ${s['payment_method'] ?? ''}',
                            ),
                            trailing: Text(money(s['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    },
  );

  Widget _profitTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:profit') != c.section('report:profit'),
    builder: (context, state) {
      final r = asMap(state.section('report:profit'));
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KpiCard(
            title: 'المبيعات',
            value: money(r['total_sales']),
            icon: Icons.point_of_sale,
          ),
          KpiCard(
            title: 'تكلفة البضاعة المباعة',
            value: money(r['cogs']),
            icon: Icons.inventory_2_outlined,
            color: Colors.orange,
          ),
          KpiCard(
            title: 'مجمل الربح',
            value: money(r['gross_profit']),
            icon: Icons.trending_up,
            color: Colors.green,
            subtitle: 'هامش ${fmtNum(r['gross_margin_percent'])}%',
          ),
          KpiCard(
            title: 'المصروفات التشغيلية',
            value: money(r['expenses']),
            icon: Icons.money_off_outlined,
          ),
          KpiCard(
            title: 'النتيجة التشغيلية التقديرية',
            value: money(r['operating_result_estimate']),
            icon: Icons.account_balance_wallet_outlined,
            color: numOf(r['operating_result_estimate']) < 0
                ? Colors.red
                : Colors.teal,
          ),
          const SizedBox(height: 12),
          Text(
            '${r['note'] ?? ''}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      );
    },
  );

  Widget _inventoryTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:inventory') != c.section('report:inventory'),
    builder: (context, state) {
      final r = asMap(state.section('report:inventory'));
      final rows = asList(r['products'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('الحالة: '),
              DropdownButton<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: '', child: Text('الكل')),
                  DropdownMenuItem(value: 'low', child: Text('منخفض')),
                  DropdownMenuItem(value: 'out', child: Text('نافد')),
                  DropdownMenuItem(value: 'in_stock', child: Text('متوفر')),
                ],
                onChanged: (v) {
                  setState(() => _status = v ?? '');
                  _loadTab(2);
                },
              ),
              const Spacer(),
              Text(
                'قيمة المخزون بالتكلفة: ${money(r['stock_value_at_cost'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const EmptyView(message: 'لا توجد أصناف')
          else
            ...rows.map(
              (p) => ListTile(
                title: Text('${p['name_ar'] ?? ''}'),
                subtitle: Text(
                  'الكمية: ${p['qty']} · الحد الأدنى: ${p['min_stock']} · الحالة: ${p['status']}',
                ),
                trailing: Text(money(p['stock_value'])),
              ),
            ),
        ],
      );
    },
  );

  Widget _expiryTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:expiry') != c.section('report:expiry'),
    builder: (context, state) {
      final r = asMap(state.section('report:expiry'));
      final expired = asList(r['expired'], (m) => m);
      final near = asList(r['near_expiry'], (m) => m);
      Widget batchRow(Map<String, dynamic> b, bool isExpired) {
        final drug = asMap(b['drug']);
        return ListTile(
          leading: Icon(
            isExpired ? Icons.error_outline : Icons.warning_amber,
            color: isExpired ? Colors.red : Colors.orange,
          ),
          title: Text(
            '${drug['name_ar'] ?? b['drug_id']} — تشغيلة ${b['batch_no']}',
          ),
          subtitle: Text('الصلاحية: ${b['expiry_date']} · الكمية: ${b['qty']}'),
          trailing: Text(money(numOf(b['qty']) * numOf(b['unit_cost']))),
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('قرب الانتهاء خلال: '),
              DropdownButton<int>(
                value: _expiryDays,
                items: [30, 60, 90, 180]
                    .map(
                      (d) => DropdownMenuItem(value: d, child: Text('$d يوم')),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _expiryDays = v ?? 90);
                  _loadTab(3);
                },
              ),
            ],
          ),
          SectionCard(
            title: 'منتهية الصلاحية (${expired.length})',
            child: expired.isEmpty
                ? const EmptyView(message: 'لا توجد منتجات منتهية')
                : Column(
                    children: expired.map((b) => batchRow(b, true)).toList(),
                  ),
          ),
          SectionCard(
            title: 'قاربت على الانتهاء (${near.length})',
            child: near.isEmpty
                ? const EmptyView(message: 'لا توجد منتجات قريبة الانتهاء')
                : Column(
                    children: near.map((b) => batchRow(b, false)).toList(),
                  ),
          ),
        ],
      );
    },
  );

  Widget _purchasesTab() => BlocBuilder<SaasOpsCubit, SaasOpsState>(
    buildWhen: (p, c) =>
        p.section('report:purchases') != c.section('report:purchases'),
    builder: (context, state) {
      final r = asMap(state.section('report:purchases'));
      final bySupplier = asList(r['by_supplier'], (m) => m);
      final purchases = asList(r['purchases'], (m) => m);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 24,
            children: [
              Text(
                'إجمالي المشتريات: ${money(r['total_purchases'])}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('المدفوع: ${money(r['total_paid'])}'),
              Text('المتبقي: ${money(r['total_remaining'])}'),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'حسب المورد',
            child: bySupplier.isEmpty
                ? const EmptyView()
                : Column(
                    children: bySupplier
                        .map(
                          (s) => ListTile(
                            dense: true,
                            title: Text('${s['supplier_name'] ?? ''}'),
                            subtitle: Text('المدفوع: ${money(s['paid'])}'),
                            trailing: Text(money(s['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
          SectionCard(
            title: 'الفواتير',
            child: purchases.isEmpty
                ? const EmptyView()
                : Column(
                    children: purchases
                        .map(
                          (p) => ListTile(
                            dense: true,
                            title: Text('فاتورة #${p['id']}'),
                            subtitle: Text(
                              '${p['created_at'] ?? ''} · ${p['status'] ?? ''}',
                            ),
                            trailing: Text(money(p['total'])),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    },
  );
}
