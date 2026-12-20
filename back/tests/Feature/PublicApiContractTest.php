<?php

namespace Tests\Feature;

use App\Models\ApiClient;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\StockBatch;
use App\Models\User;
use App\Notifications\ReservationStatusChanged;
use App\Services\AvailabilityService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Notifications\AnonymousNotifiable;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class PublicApiContractTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $user;

    protected Drug $drug;

    protected ApiClient $apiClient;

    protected AvailabilityService $availability;

    protected function setUp(): void
    {
        parent::setUp();
        $this->availability = app(AvailabilityService::class);

        $this->pharmacy = Pharmacy::factory()->create(['is_published' => true]);
        $this->branch = PharmacyBranch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'is_published' => true,
        ]);
        $this->user = User::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'role' => 'pharmacist',
        ]);
        $this->drug = Drug::factory()->create(['price' => 20.00]);
        $this->apiClient = ApiClient::factory()->create(['rate_limit' => 600]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);
        $this->availability->updateAvailability($this->branch->id, $this->drug->id);
    }

    protected function consumer()
    {
        return $this->withHeaders(['X-API-Key' => $this->apiClient->key]);
    }

    public function test_availability_snapshot_includes_branch_id_and_published_flag(): void
    {
        $response = $this->consumer()->getJson('/api/public/v1/availability/changes');

        $response->assertOk();
        $item = collect($response->json('items'))->firstWhere('drug_id', $this->drug->id);
        $this->assertNotNull($item);
        $this->assertEquals($this->branch->id, $item['branch_id']);
        $this->assertTrue($item['is_published']);
        $this->assertEquals('in_stock', $item['status']);
    }

    public function test_availability_delta_includes_price_only_change(): void
    {
        $snapshot = $this->consumer()->getJson('/api/public/v1/availability/changes')->assertOk();
        $cursor = $snapshot->json('next_cursor');

        // Price-only change (status stays in_stock) — previously dropped by the feed filter.
        sleep(1);
        $this->drug->update(['price' => 99.50]);
        $this->availability->updateAvailability($this->branch->id, $this->drug->id);

        $response = $this->consumer()
            ->getJson('/api/public/v1/availability/changes?cursor='.urlencode($cursor));

        $response->assertOk();
        $item = collect($response->json('items'))->firstWhere('drug_id', $this->drug->id);
        $this->assertNotNull($item, 'Price-only change must appear in the delta feed');
        $this->assertEqualsWithDelta(99.50, (float) $item['price'], 0.001);
        $this->assertEquals('in_stock', $item['status']);
    }

    public function test_drugs_feed_includes_deleted_drug_with_deleted_true(): void
    {
        $victim = Drug::factory()->create(['updated_at' => now()->subDay()]);

        $snapshot = $this->consumer()->getJson('/api/public/v1/drugs')->assertOk();
        $item = collect($snapshot->json('items'))->firstWhere('id', $victim->id);
        $this->assertNotNull($item);
        $this->assertFalse($item['deleted']);
        $cursor = $snapshot->json('next_cursor');

        sleep(1);
        $victim->update(['deleted' => true]);

        $response = $this->consumer()
            ->getJson('/api/public/v1/drugs?cursor='.urlencode($cursor));

        $response->assertOk();
        $item = collect($response->json('items'))->firstWhere('id', $victim->id);
        $this->assertNotNull($item, 'Deleted drug must be delivered in the delta feed');
        $this->assertTrue($item['deleted']);
    }

    public function test_soft_deleted_drug_is_included_as_deleted(): void
    {
        $victim = Drug::factory()->create();
        $victim->delete(); // soft delete

        $response = $this->consumer()->getJson('/api/public/v1/drugs');

        $response->assertOk();
        $item = collect($response->json('items'))->firstWhere('id', $victim->id);
        $this->assertNotNull($item);
        $this->assertTrue($item['deleted']);
    }

    public function test_create_reservation_with_pharmacy_id_and_consumer_key(): void
    {
        $response = $this->consumer()->postJson('/api/public/v1/reservations', [
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => 2,
            'patient_name' => 'Secret Patient',
            'phone' => '01000000000',
        ]);

        $response->assertCreated()
            ->assertJsonPath('status', 'pending')
            ->assertJsonPath('branch_id', $this->branch->id)
            ->assertJsonPath('pharmacy_id', $this->pharmacy->id);
        $this->assertArrayNotHasKey('patient_name', $response->json());
        $this->assertArrayNotHasKey('phone', $response->json());

        $this->assertDatabaseHas('reservations', [
            'id' => $response->json('id'),
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'status' => 'pending',
        ]);
    }

    public function test_create_reservation_with_branch_id_still_works(): void
    {
        $response = $this->consumer()->postJson('/api/public/v1/reservations', [
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug->id,
            'qty' => 1,
        ]);

        $response->assertCreated()->assertJsonPath('branch_id', $this->branch->id);
    }

    public function test_create_reservation_without_pharmacy_or_branch_fails(): void
    {
        $this->consumer()->postJson('/api/public/v1/reservations', [
            'drug_id' => $this->drug->id,
            'qty' => 1,
        ])->assertUnprocessable();
    }

    public function test_public_reservation_show_hides_pii(): void
    {
        $created = $this->consumer()->postJson('/api/public/v1/reservations', [
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => 3,
            'patient_name' => 'Secret Patient',
            'phone' => '01000000000',
            'external_ref' => 'ext-secret-1',
        ])->assertCreated();
        $id = $created->json('id');

        $response = $this->consumer()->getJson("/api/public/v1/reservations/{$id}");

        $response->assertOk()->assertJsonPath('status', 'pending');
        foreach (['patient_name', 'phone', 'external_ref', 'stock_batch_id', 'reserved_qty'] as $key) {
            $this->assertArrayNotHasKey($key, $response->json(), "Public reservation must not expose {$key}");
        }
    }

    protected function createReservationWithPii(): int
    {
        return $this->consumer()->postJson('/api/public/v1/reservations', [
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => 1,
            'patient_name' => 'Visible To Staff',
            'phone' => '01011111111',
        ])->assertCreated()->json('id');
    }

    public function test_internal_reservation_show_returns_full_record_for_same_pharmacy(): void
    {
        $id = $this->createReservationWithPii();
        $token = $this->user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson("/api/v1/reservations/{$id}")
            ->assertOk()
            ->assertJsonPath('patient_name', 'Visible To Staff');
    }

    public function test_internal_reservation_show_hides_other_pharmacy_reservation(): void
    {
        $id = $this->createReservationWithPii();

        $otherPharmacyUser = User::factory()->create([
            'pharmacy_id' => Pharmacy::factory()->create()->id,
            'branch_id' => null,
            'role' => 'pharmacist',
        ]);
        $otherToken = $otherPharmacyUser->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$otherToken}")
            ->getJson("/api/v1/reservations/{$id}")
            ->assertForbidden(); // tenant-scoped out (BelongsToPharmacy), not leaked
    }

    public function test_accept_reservation_sends_sms_to_patient(): void
    {
        Notification::fake();

        $id = $this->createReservationWithPii();

        $token = $this->user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/v1/reservations/{$id}/accept")
            ->assertOk();

        Notification::assertSentTo(new AnonymousNotifiable, ReservationStatusChanged::class, function ($notification, $channels, $notifiable) {
            return $notifiable->routeNotificationFor('sms') === '01011111111'
                && $notification->newStatus === 'accepted';
        });
    }

    public function test_reject_reservation_sends_sms_to_patient(): void
    {
        Notification::fake();

        $id = $this->createReservationWithPii();

        $token = $this->user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/v1/reservations/{$id}/reject")
            ->assertOk();

        Notification::assertSentTo(new AnonymousNotifiable, ReservationStatusChanged::class, function ($notification, $channels, $notifiable) {
            return $notifiable->routeNotificationFor('sms') === '01011111111'
                && $notification->newStatus === 'rejected';
        });
    }

    public function test_expire_reservation_sends_sms_to_patient(): void
    {
        Notification::fake();

        $id = $this->createReservationWithPii();

        $token = $this->user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/v1/reservations/{$id}/accept")
            ->assertOk();

        $this->app(\App\Services\ReservationService::class)->expire($id);

        Notification::assertSentTo(new AnonymousNotifiable, ReservationStatusChanged::class, function ($notification, $channels, $notifiable) {
            return $notifiable->routeNotificationFor('sms') === '01011111111'
                && $notification->newStatus === 'expired';
        });
    }

    public function test_reservation_without_phone_does_not_send_sms(): void
    {
        Notification::fake();

        $id = $this->consumer()->postJson('/api/public/v1/reservations', [
            'pharmacy_id' => $this->pharmacy->id,
            'drug_id' => $this->drug->id,
            'qty' => 1,
            'patient_name' => 'No Phone Patient',
        ])->assertCreated()->json('id');

        $token = $this->user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/v1/reservations/{$id}/reject")
            ->assertOk();

        Notification::assertNothingSent();
    }
}
