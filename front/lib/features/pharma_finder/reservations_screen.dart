import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/cubits.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/pos/data/models/reservation.dart';
import 'package:front/features/pos/data/repositories/reservation_repository.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  int? _selectedBranchId;
  String? _cursor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesCubit, BranchesState>(
      builder: (context, branchesState) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('الحجوزات'),
            actions: [
              if (branchesState.items.isNotEmpty)
                PopupMenuButton<int?>(
                  initialValue: _selectedBranchId,
                  onSelected: (value) {
                    setState(() {
                      _selectedBranchId = value;
                      _cursor = null;
                    });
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
          body: _buildReservationsList(),
        );
      },
    );
  }

  Widget _buildReservationsList() {
    return BlocBuilder<ReservationsCubit, ReservationsState>(
      builder: (context, state) {
        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else if (state.error != null && state.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('خطأ: ${state.error}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.read<ReservationsCubit>().load(branchId: _selectedBranchId, cursor: _cursor),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        final reservations = state.items;
        if (reservations.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('لا توجد حجوزات'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _cursor = null);
            context.read<ReservationsCubit>().load(branchId: _selectedBranchId, cursor: null);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length + (_cursor != null ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == reservations.length) {
                return _buildLoadMore();
              }
              return _ReservationCard(reservation: reservations[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildLoadMore() {
    return Center(
      child: TextButton(
        onPressed: () {
          context.read<ReservationsCubit>().load(branchId: _selectedBranchId, cursor: _cursor);
        },
        child: const Text('تحميل المزيد'),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final Reservation reservation;
  const _ReservationCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(reservation.status);
    final statusText = _getStatusText(reservation.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),
                if (reservation.externalRef != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'خارجي',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    reservation.qty.toString(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'دواء #${reservation.drugId}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (reservation.patientName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'المريض: ${reservation.patientName}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      if (reservation.phone != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'الهاتف: ${reservation.phone}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'تنتهي في: ${_formatDateTime(reservation.expiresAt)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                if (reservation.pickupDeadline != null) ...[
                  const SizedBox(width: 16),
                  Text(
                    'استلام قبل: ${_formatDateTime(reservation.pickupDeadline!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
            if (reservation.status == ReservationStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('رفض', style: TextStyle(color: Colors.red)),
                      onPressed: () => _rejectReservation(context, reservation.id),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.check, color: Colors.green),
                      label: const Text('قبول', style: TextStyle(color: Colors.green)),
                      onPressed: () => _acceptReservation(context, reservation.id),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return Colors.orange;
      case ReservationStatus.accepted:
        return Colors.green;
      case ReservationStatus.rejected:
        return Colors.red;
      case ReservationStatus.expired:
        return Colors.grey;
    }
  }

  String _getStatusText(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return 'قيد الانتظار';
      case ReservationStatus.accepted:
        return 'مقبول';
      case ReservationStatus.rejected:
        return 'مرفوض';
      case ReservationStatus.expired:
        return 'منتهي';
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateTime;
    }
  }

  Future<void> _acceptReservation(BuildContext context, int id) async {
    try {
      await context.read<ReservationsCubit>().accept(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم قبول الحجز')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _rejectReservation(BuildContext context, int id) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('سبب الرفض'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'اختياري'),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('إرسال')),
          ],
        );
      },
    );
    if (reason == null) return;

    try {
      await context.read<ReservationsCubit>().reject(id, reason: reason);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم رفض الحجز')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }
}