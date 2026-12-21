<?php

namespace App\Services;

use App\Models\Reservation;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Notifications\ReservationStatusChanged;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Illuminate\Validation\ValidationException;

class ReservationService
{
    public function __construct(
        protected AvailabilityService $availability
    ) {}

    public function create(int $pharmacyId, int $drugId, int $qty, ?string $patientName, ?string $phone): Reservation
    {
        return Reservation::create([
            'pharmacy_id' => $pharmacyId,
            'drug_id' => $drugId,
            'qty' => $qty,
            'patient_name' => $patientName,
            'phone' => $phone,
            'status' => 'pending',
            'expires_at' => now()->addHours(2),
        ]);
    }

    public function createExternal(int $pharmacyId, int $drugId, int $qty, ?string $patientName, ?string $phone, ?string $externalRef = null): Reservation
    {
        return Reservation::create([
            'pharmacy_id' => $pharmacyId,
            'drug_id' => $drugId,
            'qty' => $qty,
            'patient_name' => $patientName,
            'phone' => $phone,
            'status' => 'pending',
            'expires_at' => now()->addHours(2),
            'external_ref' => $externalRef,
        ]);
    }

    public function accept(int $reservationId): Reservation
    {
        return DB::transaction(function () use ($reservationId) {
            $reservation = Reservation::with('batch')->findOrFail($reservationId);

            if ($reservation->status !== 'pending') {
                throw ValidationException::withMessages([
                    'status' => 'Reservation is not pending.',
                ]);
            }

            if ($reservation->expires_at->isPast()) {
                throw ValidationException::withMessages([
                    'expires_at' => 'Reservation has expired.',
                ]);
            }

            // Find available batch using FEFO
            $batch = StockBatch::where('pharmacy_id', $reservation->pharmacy_id)
                ->where('drug_id', $reservation->drug_id)
                ->where('qty', '>', 0)
                ->where('expiry_date', '>=', now()->toDateString())
                ->orderBy('expiry_date')
                ->orderBy('id')
                ->lockForUpdate()
                ->first();

            if (! $batch || $batch->qty < $reservation->qty) {
                throw ValidationException::withMessages([
                    'qty' => 'Insufficient stock to fulfill reservation.',
                ]);
            }

            // Reserve the stock
            $batch->qty -= $reservation->qty;
            $batch->save();

            $reservation->update([
                'status' => 'accepted',
                'stock_batch_id' => $batch->id,
                'reserved_qty' => $reservation->qty,
                'pickup_deadline' => now()->addHours(2), // 2 hours to pick up
            ]);

            StockMovement::create([
                'pharmacy_id' => $reservation->pharmacy_id,
                'drug_id' => $reservation->drug_id,
                'stock_batch_id' => $batch->id,
                'type' => 'reservation',
                'qty_change' => -$reservation->qty,
                'ref' => 'reservation '.$reservation->id,
            ]);

            $this->availability->updateAvailability($reservation->pharmacy_id, $reservation->drug_id);

            $this->notifyStatus($reservation, 'pending', 'accepted');

            return $reservation->fresh();
        });
    }

    public function reject(int $reservationId): Reservation
    {
        $reservation = Reservation::findOrFail($reservationId);

        if ($reservation->status !== 'pending') {
            throw ValidationException::withMessages([
                'status' => 'Only pending reservations can be rejected.',
            ]);
        }

        $previous = $reservation->status;

        $reservation->update(['status' => 'rejected']);

        $this->notifyStatus($reservation, $previous, 'rejected');

        return $reservation->fresh();
    }

    public function expire(int $reservationId): void
    {
        $reservation = Reservation::findOrFail($reservationId);

        $previous = $reservation->status;

        if ($reservation->status === 'accepted' && $reservation->stock_batch_id && $reservation->reserved_qty > 0) {
            DB::transaction(function () use ($reservation) {
                $batch = StockBatch::find($reservation->stock_batch_id);
                if ($batch) {
                    $batch->qty += $reservation->reserved_qty;
                    $batch->save();
                }

                StockMovement::create([
                    'pharmacy_id' => $reservation->pharmacy_id,
                    'drug_id' => $reservation->drug_id,
                    'stock_batch_id' => $reservation->stock_batch_id,
                    'type' => 'reservation_expired',
                    'qty_change' => $reservation->reserved_qty,
                    'ref' => 'reservation expired '.$reservation->id,
                ]);

                $this->availability->updateAvailability($reservation->pharmacy_id, $reservation->drug_id);
            });
        }

        $reservation->update(['status' => 'expired']);

        $this->notifyStatus($reservation, $previous, 'expired');
    }

    /**
     * Patient-initiated cancel via the public API. Releases reserved stock
     * for accepted reservations (ledger + availability in one transaction).
     * No SMS: the patient triggered it.
     */
    public function cancel(int $reservationId): Reservation
    {
        return DB::transaction(function () use ($reservationId) {
            $reservation = Reservation::withoutGlobalScopes()->whereKey($reservationId)->lockForUpdate()->firstOrFail();

            if (! in_array($reservation->status, ['pending', 'accepted'], true)) {
                throw ValidationException::withMessages(['status' => 'لا يمكن إلغاء حجز حالته '.$reservation->status.'.']);
            }

            if ($reservation->status === 'accepted' && $reservation->stock_batch_id && $reservation->reserved_qty > 0) {
                $batch = StockBatch::withoutGlobalScopes()->find($reservation->stock_batch_id);
                $before = $batch ? (int) $batch->qty : null;
                if ($batch) {
                    $batch->qty += $reservation->reserved_qty;
                    $batch->save();
                }

                StockMovement::create([
                    'pharmacy_id' => $reservation->pharmacy_id,
                    'drug_id' => $reservation->drug_id,
                    'stock_batch_id' => $reservation->stock_batch_id,
                    'type' => 'reservation_cancelled',
                    'qty_change' => $reservation->reserved_qty,
                    'qty_before' => $before,
                    'qty_after' => $batch ? (int) $batch->qty : null,
                    'ref' => 'reservation cancelled '.$reservation->id,
                ]);

                $this->availability->updateAvailability($reservation->pharmacy_id, $reservation->drug_id);
            }

            $reservation->update(['status' => 'cancelled']);

            return $reservation;
        });
    }

    public function expireOldReservations(): int
    {
        $count = 0;

        // Expire pending reservations past their expires_at
        $expiredPending = Reservation::where('status', 'pending')
            ->where('expires_at', '<', now())
            ->get();

        foreach ($expiredPending as $reservation) {
            $reservation->update(['status' => 'expired']);
            $count++;
        }

        // Expire accepted reservations past their pickup_deadline
        $expiredAccepted = Reservation::where('status', 'accepted')
            ->where('pickup_deadline', '<', now())
            ->get();

        foreach ($expiredAccepted as $reservation) {
            $this->expire($reservation->id);
            $count++;
        }

        return $count;
    }

    protected function notifyStatus(Reservation $reservation, string $previous, string $new): void
    {
        if ($previous === $new || blank($reservation->phone)) {
            return;
        }

        Notification::route('sms', $reservation->phone)
            ->notify(new ReservationStatusChanged($reservation, $previous, $new));
    }
}
