import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/catalog/data/models/branch.dart' as branch_model;

class SyncStatusScreen extends StatelessWidget {
  final int branchId;
  const SyncStatusScreen({super.key, required this.branchId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesCubit, BranchesState>(
      builder: (context, branchesState) {
        final branch = branchesState.items.firstWhere(
          (b) => b.id == branchId,
          orElse: () => Branch(id: branchId, pharmacyId: 0, name: 'غير معروف'),
        );

        return Scaffold(
          appBar: AppBar(
            title: Text('حالة المزامنة: ${branch.name}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context.read<BranchesCubit>().getSyncStatus(branchId);
                },
              ),
            ],
          ),
          body: _buildSyncStatusBody(context),
        );
      },
    );
  }

  Widget _buildSyncStatusBody(BuildContext context) {
    return FutureBuilder<SyncStatus>(
      future: context.read<BranchesCubit>().getSyncStatus(branchId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('خطأ: ${snapshot.error}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() {});
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        } else if (snapshot.hasData) {
          return _buildSyncStatus(context, snapshot.data!);
        }
        return const Center(child: Text('لا توجد بيانات'));
      },
    );
  }

  Widget _buildSyncStatus(BuildContext context, SyncStatus status) {
    final isSynced = status.isSynced;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Card
          Card(
            color: isSynced
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.orange.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    isSynced ? Icons.cloud_done : Icons.cloud_off,
                    size: 48,
                    color: isSynced ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isSynced ? 'متم المزامنة' : 'يوجد تغييرات معلقة',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isSynced ? Colors.green : Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'التغييرات المعلقة: ${status.pendingChanges}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Details
          Text('التفاصيل', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _InfoRow(label: 'الفرع', value: status.branchName),
          _InfoRow(label: 'آخر مزامنة', value: status.lastSyncedAt ?? 'لم تتم مزامنة أبداً'),
          _InfoRow(label: 'التغييرات المعلقة', value: '${status.pendingChanges}'),
          _InfoRow(label: 'الحالة', value: isSynced ? 'متم المزامنة' : 'غير متم المزامنة'),

          const SizedBox(height: 24),

          // Actions
          Text('الإجراءات', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.sync),
                label: const Text('مزامنة الآن'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('سيتم تنفيذ المزامنة قريباً')),
                  );
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.history),
                label: const Text('سجل المزامنة'),
                onPressed: () {
                  // TODO: Show sync history
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}