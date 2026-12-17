import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/features/catalog/cubit/branches_cubit.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:front/features/sync/delta_sync.dart';
import 'package:front/l10n/app_localizations.dart';

class SyncStatusScreen extends StatefulWidget {
  final int branchId;

  const SyncStatusScreen({super.key, required this.branchId});

  @override
  State<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends State<SyncStatusScreen> {
  int _queuedCount = 0;
  int _deadLetterCount = 0;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    await context.read<BranchesCubit>().getSyncStatus(widget.branchId);
    final queue = sl<OfflineQueueService>();
    final pending = await queue.getPendingCount();
    final dead = await queue.getDeadLetterCount();
    if (!mounted) return;
    setState(() {
      _queuedCount = pending;
      _deadLetterCount = dead;
    });
  }

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    await sl<DeltaSync>().syncNow();
    if (!mounted) return;
    setState(() => _syncing = false);
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).syncCompleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncStatusTitle)),
      body: BlocBuilder<BranchesCubit, BranchesState>(
        builder: (context, state) {
          final status = state.syncStatus;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (status == null)
                  Text('${l10n.branchName}: ${widget.branchId}')
                else ...[
                  ListTile(
                    leading: const Icon(Icons.store),
                    title: Text(status.branchName),
                    subtitle: Text(
                      status.isSynced
                          ? l10n.statusSynced
                          : l10n.statusNotSynced,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.sync),
                    title: Text(
                      '${l10n.lastSyncedAt}: ${status.lastSyncedAt ?? l10n.neverSynced}',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.pending_actions),
                    title: Text(
                      '${l10n.pendingChanges}: ${status.pendingChanges}',
                    ),
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.shopping_cart_outlined),
                  title: Text('${l10n.queuedSales}: $_queuedCount'),
                ),
                if (_deadLetterCount > 0)
                  ListTile(
                    leading: Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text('$_deadLetterCount'),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _syncing ? null : _syncNow,
                  icon: _syncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync),
                  label: Text(l10n.syncNow),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
