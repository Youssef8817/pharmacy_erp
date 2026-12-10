<?php

namespace App\Models;

use App\Traits\BelongsToPharmacy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class PharmacyBranch extends Model
{
    use BelongsToPharmacy, HasFactory;

    protected $fillable = ['pharmacy_id', 'name', 'address', 'lat', 'lng', 'phone', 'is_24h', 'working_hours', 'is_published', 'last_activity_at', 'last_synced_at', 'api_key'];

    protected $casts = [
        'lat' => 'decimal:7',
        'lng' => 'decimal:7',
        'is_24h' => 'boolean',
        'working_hours' => 'array',
        'is_published' => 'boolean',
        'last_activity_at' => 'datetime',
        'last_synced_at' => 'datetime',
    ];

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public function users()
    {
        return $this->hasMany(User::class, 'branch_id');
    }

    public function stockBatches()
    {
        return $this->hasMany(StockBatch::class, 'branch_id');
    }

    public function availabilityStates()
    {
        return $this->hasMany(AvailabilityState::class, 'branch_id');
    }

    public function verifyApiKey(string $apiKey): bool
    {
        return $this->api_key && hash_equals($this->api_key, $apiKey);
    }

    public function generateApiKey(): string
    {
        $this->api_key = Str::random(64);
        $this->save();

        return $this->api_key;
    }
}
