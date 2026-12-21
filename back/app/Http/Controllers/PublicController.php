<?php

namespace App\Http\Controllers;

use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Services\CursorService;
use App\Services\ReservationService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class PublicController extends Controller
{
    public function __construct(protected CursorService $cursor) {}

    public function drugs(Request $r)
    {
        $cursor = $r->query('cursor');
        // Include deleted rows (deleted=true or soft-deleted) so consumers learn
        // about deletions via the delta feed instead of stale local copies.
        $q = Drug::withTrashed()->orderBy('updated_at')->orderBy('id');
        $q = $this->cursor->applyToQuery($q, $cursor);
        $items = $q->limit(50)->get();
        $items->each(function ($drug) {
            $drug->deleted = (bool) ($drug->deleted || $drug->trashed());
            $drug->image_url = $this->absoluteUrl($drug->image_url);
        });
        $hasMore = $items->count() === 50;
        $last = $items->last();
        $nextCursor = $last ? $this->cursor->encode($last->updated_at->format('Y-m-d H:i:s'), $last->id) : null;

        return [
            'items' => $items,
            'next_cursor' => $nextCursor,
            'has_more' => $hasMore,
        ];
    }

    public function pharmacies(Request $r)
    {
        $cursor = $r->query('cursor');
        // Include all pharmacies (published and unpublished) - unpublished will have is_published: false
        $q = Pharmacy::orderBy('updated_at')->orderBy('id');
        $q = $this->cursor->applyToQuery($q, $cursor);
        $items = $q->limit(50)->get();
        $items->each(fn ($p) => $p->image_url = $this->absoluteUrl($p->image_url));
        $hasMore = $items->count() === 50;
        $last = $items->last();
        $nextCursor = $last ? $this->cursor->encode($last->updated_at->format('Y-m-d H:i:s'), $last->id) : null;

        return [
            'items' => $items,
            'next_cursor' => $nextCursor,
            'has_more' => $hasMore,
        ];
    }

    public function availabilityChanges(Request $r)
    {
        $cursor = $r->query('cursor');
        $limit = min((int) $r->query('limit', 500), 500);

        // Snapshot (no cursor) returns ALL current rows. Delta (with cursor)
        // returns rows changed since the cursor. AvailabilityService only bumps
        // updated_at when status OR price actually changed, so the cursor alone
        // is the correct change filter — filtering on previous_status dropped
        // price-only changes and rows that ever had a price-only update.
        // Unpublished pharmacies keep their rows with is_published:false
        // (per business invariant I4.4: unpublish = flag in feed, not removal).
        $q = AvailabilityState::with(['pharmacy' => fn ($q) => $q->select('id', 'is_published')])
            ->orderBy('updated_at')
            ->orderBy('id');

        $q = $this->cursor->applyToQuery($q, $cursor);
        $rows = $q->limit($limit)->get();
        $hasMore = $rows->count() === $limit;
        $last = $rows->last();
        $nextCursor = $last ? $this->cursor->encode($last->updated_at->format('Y-m-d H:i:s'), $last->id) : null;

        // Transform to include pharmacy is_published status
        $items = $rows->map(function ($row) {
            return [
                'pharmacy_id' => $row->pharmacy_id,
                'drug_id' => $row->drug_id,
                'status' => $row->status,
                'price' => $row->price,
                'updated_at' => $row->updated_at->toISOString(),
                'is_published' => $row->pharmacy?->is_published ?? false,
            ];
        })->toArray();

        return [
            'items' => $items,
            'next_cursor' => $nextCursor,
            'has_more' => $hasMore,
        ];
    }

    public function togglePublish(Request $request)
    {
        $p = Pharmacy::find($request->user('sanctum')->pharmacy_id);
        if (! $p) {
            abort(404);
        }
        $p->is_published = ! $p->is_published;
        $p->save();

        return ['is_published' => $p->is_published];
    }

    public function createExternalReservation(Request $request, ReservationService $reservationService)
    {
        // Consumer contract: the ratelimit middleware already authenticated the
        // caller's ApiClient key. pharmacy_id identifies the target pharmacy.
        $request->validate([
            'pharmacy_id' => 'required|exists:pharmacies,id',
            'drug_id' => 'required|exists:drugs,id',
            'qty' => 'required|integer|min:1',
            'patient_name' => 'nullable|string|max:255',
            'phone' => 'nullable|string|max:50',
            'external_ref' => 'nullable|string|max:255',
        ]);

        $pharmacyId = (int) $request->pharmacy_id;

        $pharmacy = Pharmacy::where('id', $pharmacyId)->where('is_published', true)->first();
        if (! $pharmacy) {
            abort(404, 'Pharmacy not found or not published.');
        }

        $reservation = $reservationService->createExternal(
            $pharmacyId,
            $request->drug_id,
            $request->qty,
            $request->patient_name,
            $request->phone,
            $request->external_ref
        );

        return response()->json([
            'id' => $reservation->id,
            'pharmacy_id' => $reservation->pharmacy_id,
            'drug_id' => $reservation->drug_id,
            'qty' => $reservation->qty,
            'status' => $reservation->status,
            'expires_at' => $reservation->expires_at?->toISOString(),
            'created_at' => $reservation->created_at?->toISOString(),
            'updated_at' => $reservation->updated_at?->toISOString(),
        ], 201);
    }

    public function cancelExternalReservation(int $id, ReservationService $reservationService)
    {
        $reservation = $reservationService->cancel($id);

        return response()->json(['id' => $reservation->id, 'status' => $reservation->status]);
    }

    /** DB stores public-relative paths (/images/...); consumers get absolute URLs. */
    private function absoluteUrl(?string $path): ?string
    {
        if (blank($path)) {
            return null;
        }

        return preg_match('#^https?://#i', $path) ? $path : url($path);
    }
}
