import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Entry point to the back-office screens, filtered by the user's permissions.
class ManagementScreen extends StatelessWidget {
  const ManagementScreen({super.key});

  static const entries = <(String permission, String route, IconData icon, String label)>[
    ('cashbox', '/cashbox', LucideIcons.wallet, 'الخزنة والورديات'),
    ('products', '/products', LucideIcons.pill, 'الأصناف'),
    ('purchases', '/purchases', LucideIcons.truck, 'المشتريات'),
    ('suppliers', '/suppliers', LucideIcons.building2, 'الموردين'),
    ('returns', '/returns', LucideIcons.undo2, 'المرتجعات'),
    ('stocktaking', '/stocktakes', LucideIcons.clipboardCheck, 'الجرد'),
    ('financials', '/financials', LucideIcons.landmark, 'المالية والمصروفات'),
    ('pharmacies', '/pharmacies', LucideIcons.store, 'الصيدليات'),
  ];

  static bool hasAnyEntry(AuthState auth) =>
      auth is AuthAuthenticated &&
      entries.any((e) => auth.user.hasPermission(e.$1));

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final visible = auth is AuthAuthenticated
        ? entries.where((e) => auth.user.hasPermission(e.$1)).toList()
        : const <(String, String, IconData, String)>[];

    return Scaffold(
      appBar: AppBar(title: const Text('الإدارة')),
      body: GridView.extent(
        padding: const EdgeInsets.all(DesignTokens.space4),
        maxCrossAxisExtent: 240,
        mainAxisSpacing: DesignTokens.space3,
        crossAxisSpacing: DesignTokens.space3,
        childAspectRatio: 1.6,
        children: [
          for (final (_, route, icon, label) in visible)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push(route),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 32),
                    const SizedBox(height: DesignTokens.space2),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
