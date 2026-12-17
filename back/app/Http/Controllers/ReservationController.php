<?php

namespace App\Http\Controllers;

use App\Models\Reservation;
use App\Services\ReservationService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class ReservationController extends Controller
{
    public function __construct(protected ReservationService $reservations) {}

    public function store(Request $r)
    {
        $r->validate([
            'pharmacy_id' => 'required|exists:pharmacies,id',
            'drug_id' => 'required|exists:drugs,id',
            'qty' => 'required|integer|min:1',
            'patient_name' => 'nullable|string',
            'phone' => 'nullable|string',
        ]);

        return $this->reservations->create(
            $r->pharmacy_id,
            $r->drug_id,
            $r->qty,
            $r->patient_name,
            $r->phone
        );
    }

    public function show(Request $request, int $id)
    {
        // Internal (staff) representation: full record, same-pharmacy users only.
        $reservation = Reservation::findOrFail($id);
        $user = $request->user('sanctum');

        if ($reservation->pharmacy_id !== $user->pharmacy_id) {
            return response()->json(['message' => 'Forbidden: reservation belongs to another pharmacy'], 403);
        }

        return $reservation;
    }

    public function publicShow(int $id)
    {
        // Public (consumer polling) representation: status tracking only.
        // Never expose patient_name, phone, external_ref or stock internals.
        $reservation = Reservation::findOrFail($id);

        return [
            'id' => $reservation->id,
            'pharmacy_id' => $reservation->pharmacy_id,
            'branch_id' => $reservation->branch_id,
            'drug_id' => $reservation->drug_id,
            'qty' => $reservation->qty,
            'status' => $reservation->status,
            'expires_at' => $reservation->expires_at?->toISOString(),
            'pickup_deadline' => $reservation->pickup_deadline?->toISOString(),
            'created_at' => $reservation->created_at?->toISOString(),
            'updated_at' => $reservation->updated_at?->toISOString(),
        ];
    }

    public function accept(Request $request, int $id)
    {
        $reservation = Reservation::findOrFail($id);
        $user = $request->user('sanctum');

        // Authorization: only users from the same pharmacy can accept
        if ($reservation->pharmacy_id !== $user->pharmacy_id) {
            return response()->json(['message' => 'Forbidden: reservation belongs to another pharmacy'], 403);
        }

        try {
            return $this->reservations->accept($id);
        } catch (ValidationException $e) {
            return response()->json(['message' => $e->getMessage()], 422);
        }
    }

    public function reject(Request $request, int $id)
    {
        $reservation = Reservation::findOrFail($id);
        $user = $request->user('sanctum');

        // Authorization: only users from the same pharmacy can reject
        if ($reservation->pharmacy_id !== $user->pharmacy_id) {
            return response()->json(['message' => 'Forbidden: reservation belongs to another pharmacy'], 403);
        }

        try {
            return $this->reservations->reject($id);
        } catch (ValidationException $e) {
            return response()->json(['message' => $e->getMessage()], 422);
        }
    }
}
