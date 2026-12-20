import 'package:flutter/material.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UnifiedInventoryScreen extends StatefulWidget {
  const UnifiedInventoryScreen({super.key});

  @override
  State<UnifiedInventoryScreen> createState() => _UnifiedInventoryScreenState();
}

class _UnifiedInventoryScreenState extends State<UnifiedInventoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _expandedFilters = false;

  final List<Map<String, dynamic>> _products = const [
    {
      'name': 'Paracetamol 500mg',
      'category': 'Analgesics',
      'qty': 120,
      'min': 50,
      'unitPrice': 2.50,
      'supplier': 'PharmaCo',
      'status': 'in_stock',
    },
    {
      'name': 'Amoxicillin 250mg',
      'category': 'Antibiotics',
      'qty': 8,
      'min': 30,
      'unitPrice': 4.20,
      'supplier': 'MediSupply',
      'status': 'low_stock',
    },
    {
      'name': 'Omeprazole 20mg',
      'category': 'Gastro',
      'qty': 0,
      'min': 20,
      'unitPrice': 3.10,
      'supplier': 'PharmaCo',
      'status': 'out_of_stock',
    },
    {
      'name': 'Lisinopril 10mg',
      'category': 'Cardio',
      'qty': 45,
      'min': 25,
      'unitPrice': 1.80,
      'supplier': 'MediSupply',
      'status': 'in_stock',
    },
    {
      'name': 'Atorvastatin 20mg',
      'category': 'Cardio',
      'qty': 3,
      'min': 15,
      'unitPrice': 5.40,
      'supplier': 'HealthDist',
      'status': 'low_stock',
    },
    {
      'name': 'Insulin Glargine',
      'category': 'Diabetes',
      'qty': 12,
      'min': 10,
      'unitPrice': 45.00,
      'supplier': 'BioMed',
      'status': 'in_stock',
    },
  ];

  final List<Map<String, dynamic>> _batches = const [
    {
      'drug': 'Paracetamol 500mg',
      'batchNo': 'B-2025-001',
      'expiry': '2026-06-15',
      'qty': 80,
      'supplier': 'PharmaCo',
      'purchasedAt': '2025-06-15',
      'remaining': 80,
    },
    {
      'drug': 'Amoxicillin 250mg',
      'batchNo': 'B-2025-014',
      'expiry': '2026-03-20',
      'qty': 50,
      'supplier': 'MediSupply',
      'purchasedAt': '2025-03-20',
      'remaining': 8,
    },
    {
      'drug': 'Omeprazole 20mg',
      'batchNo': 'B-2025-022',
      'expiry': '2025-11-10',
      'qty': 30,
      'supplier': 'PharmaCo',
      'purchasedAt': '2025-05-10',
      'remaining': 0,
    },
    {
      'drug': 'Insulin Glargine',
      'batchNo': 'B-2025-033',
      'expiry': '2026-01-05',
      'qty': 20,
      'supplier': 'BioMed',
      'purchasedAt': '2025-07-05',
      'remaining': 12,
    },
  ];

  final List<Map<String, dynamic>> _purchases = const [
    {
      'supplier': 'PharmaCo',
      'invoiceNo': 'INV-1001',
      'amount': 1250.00,
      'date': '2025-06-10',
      'status': 'received',
    },
    {
      'supplier': 'MediSupply',
      'invoiceNo': 'INV-1002',
      'amount': 840.00,
      'date': '2025-05-20',
      'status': 'received',
    },
    {
      'supplier': 'BioMed',
      'invoiceNo': 'INV-1003',
      'amount': 2250.00,
      'date': '2025-07-01',
      'status': 'pending',
    },
  ];

  final List<Map<String, dynamic>> _suppliers = const [
    {
      'name': 'PharmaCo',
      'contact': 'sales@pharmaco.com',
      'phone': '+1-555-0101',
      'city': 'Cairo',
      'products': 3,
    },
    {
      'name': 'MediSupply',
      'contact': 'orders@medisupply.com',
      'phone': '+1-555-0102',
      'city': 'Giza',
      'products': 2,
    },
    {
      'name': 'BioMed',
      'contact': 'supply@bimed.com',
      'phone': '+1-555-0103',
      'city': 'Alexandria',
      'products': 1,
    },
  ];

  final List<Map<String, dynamic>> _returns = const [
    {
      'drug': 'Paracetamol 500mg',
      'qty': 5,
      'reason': 'Damaged packaging',
      'date': '2025-06-12',
      'type': 'customer',
    },
    {
      'drug': 'Amoxicillin 250mg',
      'qty': 2,
      'reason': 'Expired batch',
      'date': '2025-05-18',
      'type': 'supplier',
    },
  ];

  final List<Map<String, dynamic>> _stocktakes = const [
    {
      'name': 'Q3 Physical Count',
      'date': '2025-09-30',
      'items': 45,
      'variance': 3,
      'status': 'completed',
    },
    {
      'name': 'Monthly Cycle Count',
      'date': '2025-08-15',
      'items': 20,
      'variance': 0,
      'status': 'completed',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 10, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.unifiedInventoryTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => setState(() => _expandedFilters = !_expandedFilters),
          ),
          IconButton(
            icon: const Icon(LucideIcons.download),
            tooltip: l10n.exportCsv,
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(LucideIcons.inbox),
            tooltip: l10n.importCsv,
            onPressed: () {},
          ),
        ],
        bottom: _expandedFilters ? _buildFilterBar(l10n) : null,
      ),
      body: Column(
        children: [
          if (!_expandedFilters) _buildHealthSummary(l10n),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProductsTab(l10n),
                _buildStockBatchesTab(l10n),
                _buildNearExpiryTab(l10n),
                _buildExpiredItemsTab(l10n),
                _buildLowStockTab(l10n),
                _buildPurchasesTab(l10n),
                _buildSuppliersTab(l10n),
                _buildReturnsTab(l10n),
                _buildStocktakingTab(l10n),
                _buildExpiryTimelineTab(l10n, Theme.of(context)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: AppColors.electricTeal,
        labelColor: AppColors.midnightNavy,
        unselectedLabelColor: AppColors.textSecondary,
        tabs: [
          Tab(text: l10n.tabProducts),
          Tab(text: l10n.tabStockBatches),
          Tab(text: l10n.tabNearExpiry),
          Tab(text: l10n.tabExpiredItems),
          Tab(text: l10n.tabLowStock),
          Tab(text: l10n.tabPurchases),
          Tab(text: l10n.tabSuppliers),
          Tab(text: l10n.tabReturns),
          Tab(text: l10n.tabStocktaking),
          Tab(text: l10n.tabStockHealth),
        ],
      ),
      floatingActionButton: _buildFab(l10n),
    );
  }

  PreferredSizeWidget _buildFilterBar(AppLocalizations l10n) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(120),
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.all(DesignTokens.space3),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                prefixIcon: const Icon(Icons.search, size: DesignTokens.iconSm),
                filled: true,
                fillColor: AppColors.cloudWhite,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.space2),
            Row(
              children: [
                _buildFilterChip(l10n.filterByCategory, 'category'),
                const SizedBox(width: DesignTokens.space2),
                _buildFilterChip(l10n.filterByStatus, 'status'),
                const SizedBox(width: DesignTokens.space2),
                _buildFilterChip(l10n.filterBySupplier, 'supplier'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    return FilterChip(
      label: Text(label),
      onSelected: (_) {},
      selected: false,
      side: BorderSide(color: AppColors.borderLight),
    );
  }

  Widget _buildHealthSummary(AppLocalizations l10n) {
    final lowStock = _products.where((p) => (p['qty'] as int) <= (p['min'] as int) && (p['qty'] as int) > 0).length;
    final outStock = _products.where((p) => (p['qty'] as int) == 0).length;
    final nearExpiry = _batches
        .where((b) => DateTime.parse(b['expiry'] as String).isBefore(DateTime.now().add(const Duration(days: 30))))
        .length;
    final expired = _batches
        .where((b) => DateTime.parse(b['expiry'] as String).isBefore(DateTime.now()))
        .length;

    final cards = [
      _healthCard(l10n.totalProducts, '${_products.length}', AppColors.midnightNavy, LucideIcons.package),
      _healthCard(
        l10n.totalQuantity,
        '${_products.fold<int>(0, (s, p) => s + (p['qty'] as int))}',
        AppColors.electricTeal,
        LucideIcons.box,
      ),
      _healthCard(
        l10n.stockValue,
        '\$${_products.fold<double>(0, (s, p) => s + (p['qty'] as int) * (p['unitPrice'] as double)).toStringAsFixed(2)}',
        AppColors.skyBlue,
        LucideIcons.dollarSign,
      ),
      _healthCard(l10n.lowStockCount, '$lowStock', AppColors.warningAmber, LucideIcons.alertTriangle),
      _healthCard(l10n.outOfStockCount, '$outStock', AppColors.errorCoral, LucideIcons.circleOff),
      _healthCard(l10n.nearExpiryCount, '$nearExpiry', AppColors.warningAmber, LucideIcons.clock),
      _healthCard(l10n.expiredCount, '$expired', AppColors.errorCoral, LucideIcons.x),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(DesignTokens.space3),
          child: Text(
            l10n.stockHealthSummary,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            itemBuilder: (_, i) => Padding(
              padding: EdgeInsets.fromLTRB(
                i == 0 ? DesignTokens.space3 : 0,
                DesignTokens.space3,
                i == cards.length - 1 ? DesignTokens.space3 : 0,
                DesignTokens.space3,
              ),
              child: cards[i],
            ),
          ),
        ),
      ],
    );
  }

  Widget _healthCard(String label, String value, Color color, IconData icon) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(DesignTokens.space3),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildFab(AppLocalizations l10n) {
    switch (_tabController.index) {
      case 0:
        return FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(l10n.addProduct),
          onPressed: () {},
          backgroundColor: AppColors.midnightNavy,
        );
      case 5:
        return FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(l10n.addPurchase),
          onPressed: () {},
          backgroundColor: AppColors.midnightNavy,
        );
      case 6:
        return FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(l10n.addSupplier),
          onPressed: () {},
          backgroundColor: AppColors.midnightNavy,
        );
      case 8:
        return FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: Text(l10n.createStocktake),
          onPressed: () {},
          backgroundColor: AppColors.midnightNavy,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProductsTab(AppLocalizations l10n) {
    if (_products.isEmpty) return _emptyState(l10n.noProducts);
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (_, i) => _productRow(_products[i], l10n),
    );
  }

  Widget _productRow(Map<String, dynamic> p, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: CircleAvatar(child: Text((p['name'] as String)[0])),
        title: Text(p['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${p['category']}  •  ${l10n.supplierLabel}: ${p['supplier']}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('\$${p['unitPrice']}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            _statusBadge(p['status'] as String, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBatchesTab(AppLocalizations l10n) {
    if (_batches.isEmpty) return _emptyState(l10n.noBatches);
    return ListView.builder(
      itemCount: _batches.length,
      itemBuilder: (_, i) => _batchRow(_batches[i], l10n),
    );
  }

  Widget _batchRow(Map<String, dynamic> b, AppLocalizations l10n) {
    final expiry = DateTime.parse(b['expiry'] as String);
    final isNear = expiry.isBefore(DateTime.now().add(const Duration(days: 30)));
    final isExpired = expiry.isBefore(DateTime.now());
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        title: Text(b['drug'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.batchLabel}: ${b['batchNo']}  •  ${l10n.supplierLabel}: ${b['supplier']}'),
            Text('${l10n.purchasedAtLabel}: ${b['purchasedAt']}  •  ${l10n.expiryLabel}: ${b['expiry']}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${b['remaining']}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            _statusBadge(isExpired ? 'expired' : (isNear ? 'near_expiry' : 'in_stock'), l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildNearExpiryTab(AppLocalizations l10n) {
    final near = _batches.where((b) {
      final e = DateTime.parse(b['expiry'] as String);
      return e.isAfter(DateTime.now()) && e.isBefore(DateTime.now().add(const Duration(days: 30)));
    }).toList();
    if (near.isEmpty) return _emptyState(l10n.noBatches);
    return ListView.builder(
      itemCount: near.length,
      itemBuilder: (_, i) => _batchRow(near[i], l10n),
    );
  }

  Widget _buildExpiredItemsTab(AppLocalizations l10n) {
    final expired = _batches.where((b) => DateTime.parse(b['expiry'] as String).isBefore(DateTime.now())).toList();
    if (expired.isEmpty) return _emptyState(l10n.noBatches);
    return ListView.builder(
      itemCount: expired.length,
      itemBuilder: (_, i) => _batchRow(expired[i], l10n),
    );
  }

  Widget _buildLowStockTab(AppLocalizations l10n) {
    final low = _products.where((p) => (p['qty'] as int) <= (p['min'] as int) && (p['qty'] as int) > 0).toList();
    if (low.isEmpty) return _emptyState(l10n.noProducts);
    return ListView.builder(
      itemCount: low.length,
      itemBuilder: (_, i) => _productRow(low[i], l10n),
    );
  }

  Widget _buildPurchasesTab(AppLocalizations l10n) {
    if (_purchases.isEmpty) return _emptyState(l10n.noPurchases);
    return ListView.builder(
      itemCount: _purchases.length,
      itemBuilder: (_, i) => _purchaseRow(_purchases[i], l10n),
    );
  }

  Widget _purchaseRow(Map<String, dynamic> p, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        title: Text(p['supplier'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.invoiceNoLabel}: ${p['invoiceNo']}  •  ${l10n.purchasedAtLabel}: ${p['date']}'),
            Text('${l10n.amountLabel}: \$${p['amount']}'),
          ],
        ),
        trailing: _statusBadge(p['status'] as String, l10n),
      ),
    );
  }

  Widget _buildSuppliersTab(AppLocalizations l10n) {
    if (_suppliers.isEmpty) return _emptyState(l10n.noSuppliers);
    return ListView.builder(
      itemCount: _suppliers.length,
      itemBuilder: (_, i) => _supplierRow(_suppliers[i], l10n),
    );
  }

  Widget _supplierRow(Map<String, dynamic> s, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: CircleAvatar(child: Text((s['name'] as String)[0])),
        title: Text(s['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s['contact']}  •  ${s['phone']}'),
            Text('${s['city']}  •  ${l10n.availableQtyLabel}: ${s['products']} products'),
          ],
        ),
        trailing: Text('${s['products']}', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildReturnsTab(AppLocalizations l10n) {
    if (_returns.isEmpty) return _emptyState(l10n.noReturns);
    return ListView.builder(
      itemCount: _returns.length,
      itemBuilder: (_, i) => _returnRow(_returns[i], l10n),
    );
  }

  Widget _returnRow(Map<String, dynamic> r, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        title: Text(r['drug'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.returnedLabel}: ${r['qty']}  •  ${r['reason']}'),
            Text('${l10n.purchasedAtLabel}: ${r['date']}  •  ${r['type']}'),
          ],
        ),
        trailing: Text(r['type'] == 'customer' ? l10n.statusInStock : l10n.statusLowStockLabel),
      ),
    );
  }

  Widget _buildStocktakingTab(AppLocalizations l10n) {
    if (_stocktakes.isEmpty) return _emptyState(l10n.noStocktakes);
    return ListView.builder(
      itemCount: _stocktakes.length,
      itemBuilder: (_, i) => _stocktakeRow(_stocktakes[i], l10n),
    );
  }

  Widget _stocktakeRow(Map<String, dynamic> s, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        title: Text(s['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s['date']}  •  ${l10n.availableQtyLabel}: ${s['items']} items'),
            Text('variance ${s['variance']}'),
          ],
        ),
        trailing: _statusBadge(s['status'] as String, l10n),
      ),
    );
  }

  Widget _buildExpiryTimelineTab(AppLocalizations l10n, ThemeData theme) {
    final now = DateTime.now();
    final upcoming = <Map<String, dynamic>>[];
    for (final b in _batches) {
      final e = DateTime.parse(b['expiry'] as String);
      final days = e.difference(now).inDays;
      if (days > 0 && days <= 90) {
        upcoming.add({'batch': b, 'days': days, 'expiry': e});
      }
    }
    upcoming.sort((a, b) => (a['days'] as int).compareTo(b['days'] as int));
    if (upcoming.isEmpty) return _emptyState(l10n.noBatches);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(DesignTokens.space3),
          child: Text(l10n.expiryTimeline, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: upcoming.length,
            itemBuilder: (_, i) {
              final item = upcoming[i];
              final b = item['batch'] as Map<String, dynamic>;
              final days = item['days'] as int;
              final color = days <= 15 ? AppColors.errorCoral : (days <= 30 ? AppColors.warningAmber : AppColors.successGreen);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: ListTile(
                  leading: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  title: Text(b['drug'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${b['batchNo']}  •  ${l10n.expiryLabel}: ${b['expiry']}'),
                  trailing: Text('$days ${l10n.daysUntilExpiry}', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.inbox, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _statusBadge(String status, AppLocalizations l10n) {
    final (color, label) = switch (status) {
      'in_stock' => (AppColors.successGreen, l10n.statusInStock),
      'low_stock' => (AppColors.warningAmber, l10n.statusLowStockLabel),
      'out_of_stock' => (AppColors.errorCoral, l10n.statusOutOfStockLabel),
      'expired' => (AppColors.errorCoral, l10n.statusExpired),
      'near_expiry' => (AppColors.warningAmber, l10n.statusNearExpiry),
      'received' => (AppColors.successGreen, 'Received'),
      'pending' => (AppColors.warningAmber, 'Pending'),
      'completed' => (AppColors.successGreen, 'Completed'),
      _ => (AppColors.textMuted, status),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
