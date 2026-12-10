<?php

namespace Tests\Feature;

use App\Models\ApiClient;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PharmacyBranch;
use App\Models\StockBatch;
use App\Models\User;
use App\Services\AvailabilityService;
use App\Services\CursorService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CursorPaginationTest extends TestCase
{
    use RefreshDatabase;

    protected Pharmacy $pharmacy;

    protected PharmacyBranch $branch;

    protected User $user;

    protected Drug $drug1;

    protected Drug $drug2;

    protected Drug $drug3;

    protected AvailabilityService $availability;

    protected CursorService $cursor;

    protected function setUp(): void
    {
        parent::setUp();
        $this->availability = app(AvailabilityService::class);
        $this->cursor = app(CursorService::class);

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

        $this->drug1 = Drug::factory()->create(['price' => 10.00, 'updated_at' => now()->subDays(2)]);
        $this->drug2 = Drug::factory()->create(['price' => 20.00, 'updated_at' => now()->subDays(1)]);
        $this->drug3 = Drug::factory()->create(['price' => 30.00, 'updated_at' => now()]);

        // Create availability states
        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug1->id,
            'qty' => 15,
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug2->id,
            'qty' => 5,
            'expiry_date' => now()->addDays(100),
        ]);

        StockBatch::factory()->create([
            'pharmacy_id' => $this->pharmacy->id,
            'branch_id' => $this->branch->id,
            'drug_id' => $this->drug3->id,
            'qty' => 0,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->availability->updateAvailability($this->branch->id, $this->drug1->id);
        $this->availability->updateAvailability($this->branch->id, $this->drug2->id);
        $this->availability->updateAvailability($this->branch->id, $this->drug3->id);
    }

    public function test_cursor_encode_decode(): void
    {
        $updatedAt = now()->format('Y-m-d H:i:s');
        $id = 123;

        $encoded = $this->cursor->encode($updatedAt, $id);
        $decoded = $this->cursor->decode($encoded);

        $this->assertNotNull($decoded);
        $this->assertEquals($updatedAt, $decoded['u']);
        $this->assertEquals($id, $decoded['i']);
    }

    public function test_cursor_decode_invalid_returns_null(): void
    {
        $decoded = $this->cursor->decode('invalid');
        $this->assertNull($decoded);

        $decoded = $this->cursor->decode(base64_encode('not-json'));
        $this->assertNull($decoded);

        $decoded = $this->cursor->decode(base64_encode(json_encode(['u' => 'only-u'])));
        $this->assertNull($decoded);
    }

    public function test_drugs_endpoint_cursor_pagination(): void
    {
        // Create API key for testing
        $apiClient = ApiClient::factory()->create();

        // First page (no cursor)
        $response = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/drugs');

        $response->assertOk();
        $data = $response->json();

        $this->assertArrayHasKey('items', $data);
        $this->assertArrayHasKey('next_cursor', $data);
        $this->assertArrayHasKey('has_more', $data);
        $this->assertCount(3, $data['items']); // 3 drugs created
        $this->assertFalse($data['has_more']);
        $this->assertNotNull($data['next_cursor']);
    }

    public function test_pharmacies_endpoint_cursor_pagination(): void
    {
        $pharmacy2 = Pharmacy::factory()->create(['name' => 'Pharmacy 2', 'is_published' => true]);
        $pharmacy3 = Pharmacy::factory()->create(['name' => 'Pharmacy 3', 'is_published' => true]);

        $apiClient = ApiClient::factory()->create();

        $response = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/pharmacies');

        $response->assertOk();
        $data = $response->json();

        $this->assertCount(3, $data['items']);
        $this->assertFalse($data['has_more']);
    }

    public function test_availability_changes_endpoint_cursor_pagination(): void
    {
        $apiClient = ApiClient::factory()->create();

        // First request - should get all 3 availability states (snapshot)
        $response = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');

        $response->assertOk();
        $data = $response->json();

        $this->assertCount(3, $data['items']);
        $this->assertNotNull($data['next_cursor']);
        $this->assertFalse($data['has_more']); // Only 3 items, limit is 500

        // Second request with cursor - should get no more items (idempotent)
        $response2 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes?cursor='.urlencode($data['next_cursor']));

        $response2->assertOk();
        $data2 = $response2->json();

        $this->assertCount(0, $data2['items']);
        $this->assertNull($data2['next_cursor']);
        $this->assertFalse($data2['has_more']);
    }

    public function test_availability_changes_idempotent(): void
    {
        $apiClient = ApiClient::factory()->create();

        // Request same page twice
        $response1 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');

        $response2 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');

        $data1 = $response1->json();
        $data2 = $response2->json();

        $this->assertEquals($data1['items'], $data2['items']);
        $this->assertEquals($data1['next_cursor'], $data2['next_cursor']);
        $this->assertEquals($data1['has_more'], $data2['has_more']);
    }

    public function test_availability_changes_only_returns_changed_status(): void
    {
        $apiClient = ApiClient::factory()->create();

        // Initial snapshot
        $response1 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');
        $data1 = $response1->json();

        $cursor = $data1['next_cursor'];

        // Update one drug's stock to trigger status change
        StockBatch::where('pharmacy_id', $this->pharmacy->id)
            ->where('drug_id', $this->drug1->id)
            ->update(['qty' => 5]); // Change from in_stock to low

        // Ensure updated_at is different (SQLite has second precision only)
        sleep(1);

        $this->availability->updateAvailability($this->pharmacy->id, $this->drug1->id);

        // Request with cursor - should only get the changed item
        $response2 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes?cursor='.urlencode($cursor));
        $data2 = $response2->json();

        $this->assertCount(1, $data2['items']);
        $this->assertEquals($this->drug1->id, $data2['items'][0]['drug_id']);
        $this->assertEquals('low', $data2['items'][0]['status']);
    }

    public function test_availability_changes_excludes_unchanged(): void
    {
        $apiClient = ApiClient::factory()->create();

        // Initial snapshot
        $response1 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');
        $data1 = $response1->json();
        $cursor = $data1['next_cursor'];

        // Update availability without status change (same status, price unchanged)
        $this->availability->updateAvailability($this->pharmacy->id, $this->drug1->id);

        // Request with cursor - should get no items (no status change)
        $response2 = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes?cursor='.urlencode($cursor));
        $data2 = $response2->json();

        $this->assertCount(0, $data2['items']);
    }

    public function test_unpublished_pharmacy_in_availability_feed_with_flag(): void
    {
        $unpublishedPharmacy = Pharmacy::factory()->create(['name' => 'Unpublished', 'is_published' => false]);
        $unpublishedBranch = PharmacyBranch::factory()->create([
            'pharmacy_id' => $unpublishedPharmacy->id,
            'is_published' => false,
        ]);
        $unpublishedDrug = Drug::factory()->create(['price' => 40.00]);

        StockBatch::factory()->create([
            'pharmacy_id' => $unpublishedPharmacy->id,
            'branch_id' => $unpublishedBranch->id,
            'drug_id' => $unpublishedDrug->id,
            'qty' => 10,
            'expiry_date' => now()->addDays(100),
        ]);

        $this->availability->updateAvailability($unpublishedBranch->id, $unpublishedDrug->id);

        $apiClient = ApiClient::factory()->create();

        $response = $this->withHeaders(['X-API-Key' => $apiClient->key])
            ->getJson('/api/public/v1/availability/changes');

        $data = $response->json();

        // Should have 4 items: 3 from published pharmacy + 1 from unpublished pharmacy
        $this->assertCount(4, $data['items']);

        // Unpublished pharmacy item should have is_published: false
        $unpublishedItem = collect($data['items'])->firstWhere('pharmacy_id', $unpublishedPharmacy->id);
        $this->assertNotNull($unpublishedItem);
        $this->assertEquals(false, $unpublishedItem['is_published']);

        // Published pharmacy items should have is_published: true
        foreach ($data['items'] as $item) {
            if ($item['pharmacy_id'] === $this->pharmacy->id) {
                $this->assertEquals(true, $item['is_published']);
            }
        }
    }
}
