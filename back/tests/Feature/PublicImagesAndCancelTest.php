<?php

namespace Tests\Feature;

use App\Models\ApiClient;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\Reservation;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Services\AvailabilityService;
use App\Services\ReservationService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PublicImagesAndCancelTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected Drug $drug;

    protected StockBatch $batch;

    protected ApiClient $apiClient;

    protected function setUp(): void
    {
        parent::setUp();

        $this->pharmacy = Pharmacy::factory()->create(['is_published' => true, 'image_url' => '/images/pharmacies/pharmacy-1.jpg']);
        $this->drug = Drug::factory()->create(['price' => 20.00, 'image_url' => '/images/drugs/tablet-1.jpg']);
        $this->apiClient = ApiClient::factory()->create(['rate_limit' => 600]);
        $this->batch = StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);
        app(AvailabilityService::class)->updateAvailability($this->pharmacy->id, $this->drug->id);
    }

    protected function consumer()
    {
        return $this->withHeaders(['X-API-Key' => $this->apiClient->key]);
    }

    public function test_public_drugs_expose_absolute_image_url(): void
    {
        $item = collect($this->consumer()->getJson('/api/public/v1/drugs')->assertOk()->json('items'))
            ->firstWhere('id', $this->drug->id);

        $this->assertSame(url('/images/drugs/tablet-1.jpg'), $item['image_url']);
    }

    public function test_public_drugs_image_url_is_null_when_missing(): void
    {
        $other = Drug::factory()->create(['image_url' => null]);

        $item = collect($this->consumer()->getJson('/api/public/v1/drugs')->json('items'))->firstWhere('id', $other->id);

        $this->assertArrayHasKey('image_url', $item);
        $this->assertNull($item['image_url']);
    }

    public function test_public_pharmacies_expose_absolute_image_url(): void
    {
        $item = collect($this->consumer()->getJson('/api/public/v1/pharmacies')->assertOk()->json('items'))
            ->firstWhere('id', $this->pharmacy->id);

        $this->assertSame(url('/images/pharmacies/pharmacy-1.jpg'), $item['image_url']);
    }

    public function test_image_change_appears_in_drugs_delta(): void
    {
        $cursor = $this->consumer()->getJson('/api/public/v1/drugs')->json('next_cursor');

        $this->travel(5)->seconds();
        $this->drug->update(['image_url' => '/images/drugs/capsule-1.jpg']);

        $items = $this->consumer()->getJson('/api/public/v1/drugs?cursor='.urlencode($cursor))->json('items');
        $this->assertSame(url('/images/drugs/capsule-1.jpg'), collect($items)->firstWhere('id', $this->drug->id)['image_url']);
    }

    protected function createReservation(int $qty = 3): int
    {
        return $this->consumer()->postJson('/api/public/v1/reservations', [
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => $qty,
        ])->assertCreated()->json('id');
    }

    public function test_cancel_pending_reservation(): void
    {
        $id = $this->createReservation();

        $this->consumer()->postJson("/api/public/v1/reservations/{$id}/cancel")
            ->assertOk()->assertExactJson(['id' => $id, 'status' => 'cancelled']);

        $this->assertSame(15, $this->batch->fresh()->qty);
        $this->assertSame('cancelled', Reservation::withoutGlobalScopes()->find($id)->status);
    }

    public function test_cancel_accepted_reservation_releases_stock(): void
    {
        $id = $this->createReservation(3);
        app(ReservationService::class)->accept($id);
        $this->assertSame(12, $this->batch->fresh()->qty);

        $this->consumer()->postJson("/api/public/v1/reservations/{$id}/cancel")->assertOk()->assertJsonPath('status', 'cancelled');

        $this->assertSame(15, $this->batch->fresh()->qty);
        $this->assertDatabaseHas('stock_movements', [
            'stock_batch_id' => $this->batch->id,
            'type' => 'reservation_cancelled',
            'qty_change' => 3,
        ]);
        $this->assertSame(1, StockMovement::withoutGlobalScopes()->where('type', 'reservation_cancelled')->count());
    }

    public function test_cancel_rejects_non_cancellable_status(): void
    {
        $id = $this->createReservation();
        Reservation::withoutGlobalScopes()->whereKey($id)->update(['status' => 'completed']);

        $this->consumer()->postJson("/api/public/v1/reservations/{$id}/cancel")->assertStatus(422);
    }

    public function test_cancel_twice_is_rejected(): void
    {
        $id = $this->createReservation();
        $this->consumer()->postJson("/api/public/v1/reservations/{$id}/cancel")->assertOk();

        $this->consumer()->postJson("/api/public/v1/reservations/{$id}/cancel")->assertStatus(422);
    }

    public function test_cancel_unknown_reservation_returns_404(): void
    {
        $this->consumer()->postJson('/api/public/v1/reservations/999999/cancel')->assertNotFound();
    }

    public function test_cancel_requires_api_key(): void
    {
        $id = $this->createReservation();
        $this->flushHeaders();

        $this->postJson("/api/public/v1/reservations/{$id}/cancel")->assertStatus(401);
        $this->assertSame('pending', Reservation::withoutGlobalScopes()->find($id)->status);
    }
}
