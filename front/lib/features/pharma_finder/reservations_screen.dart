import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/pos/cubit/pos_state.dart';
import 'package:front/features/pos/cubit/reservations_cubit.dart';
import 'package:front/features/pos/data/models/reservation.dart';
import 'package:front/l10n/app_localizations.dart';

/// Reservation processing by ID. The backend has no reservation list
/// endpoint, so staff look a reservation up and accept/reject it here.
class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _idController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _lookup() {
    final id = int.tryParse(_idController.text.trim());
    if (id == null) return;
    context.read<ReservationsCubit>().lookup(id);
  }

  String _statusLabel(AppLocalizations l10n, ReservationStatus status) {
    return switch (status) {
      ReservationStatus.pending => status.name,
      ReservationStatus.accepted => status.name,
      ReservationStatus.rejected => status.name,
      ReservationStatus.expired => status.name,
      ReservationStatus.cancelled => status.name,
      ReservationStatus.unknown => status.name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reservationsTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('reservation-id'),
                    controller: _idController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _lookup(),
                    decoration: InputDecoration(
                      labelText: l10n.reservationId,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _lookup, child: Text(l10n.lookup)),
              ],
            ),
            const SizedBox(height: 16),
            BlocBuilder<ReservationsCubit, ReservationsState>(
              builder: (context, state) {
                if (state.status == ReservationLookupStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == ReservationLookupStatus.error) {
                  return Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Text(state.error ?? l10n.reservationNotFound),
                    ),
                  );
                }
                final reservation = state.reservation;
                if (reservation == null) {
                  return Text(
                    l10n.enterReservationId,
                    style: const TextStyle(color: Colors.grey),
                  );
                }
                final isPending =
                    reservation.status == ReservationStatus.pending;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '#${reservation.id} — ${_statusLabel(l10n, reservation.status)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l10n.drugIdLabel}: ${reservation.drugId} · '
                          '${l10n.qtyLabel}: ${reservation.qty}',
                        ),
                        if (reservation.patientName != null)
                          Text(
                            '${l10n.patientName}: ${reservation.patientName}',
                          ),
                        if (reservation.phone != null)
                          Text('${l10n.phone}: ${reservation.phone}'),
                        if (reservation.expiresAt != null)
                          Text('${l10n.expiresAt}: ${reservation.expiresAt}'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: isPending
                                    ? () => context
                                          .read<ReservationsCubit>()
                                          .accept(reservation.id)
                                    : null,
                                icon: const Icon(Icons.check),
                                label: Text(l10n.accept),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isPending
                                    ? () => context
                                          .read<ReservationsCubit>()
                                          .reject(reservation.id)
                                    : null,
                                icon: const Icon(Icons.close),
                                label: Text(l10n.reject),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
