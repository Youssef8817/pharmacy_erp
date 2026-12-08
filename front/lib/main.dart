import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:front/features/pos/pos_screen.dart';
import 'package:front/features/inventory/inventory_screen.dart';
import 'package:front/features/reports/reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PharmacyApp()));
}

class PharmacyApp extends StatelessWidget {
  const PharmacyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pharmacy ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF0D9488)),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [GoRoute(path: '/', builder: (_, __) => const _HomeShell())],
);

class _HomeShell extends StatefulWidget {
  const _HomeShell();
  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _idx = 0;
  final _pages = const [PosScreen(), InventoryScreen(), ReportsScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _idx,
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.point_of_sale), label: Text('POS')),
              NavigationRailDestination(icon: Icon(Icons.inventory_2), label: Text('المخزون')),
              NavigationRailDestination(icon: Icon(Icons.receipt_long), label: Text('التقارير')),
            ],
            onDestinationSelected: (i) => setState(() => _idx = i),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _pages[_idx]),
        ],
      ),
    );
  }
}