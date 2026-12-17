<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Pharmacy extends Model
{
    use HasFactory;

    protected $fillable = ['owner_user_id', 'code', 'trade_name', 'name', 'email', 'country', 'governorate', 'city', 'tax_id', 'license_no', 'currency', 'language', 'timezone', 'status', 'settings', 'address', 'lat', 'lng', 'phone', 'is_24h', 'working_hours', 'is_published', 'last_activity_at'];

    protected $casts = [
        'settings' => 'array',
        'lat' => 'decimal:7',
        'lng' => 'decimal:7',
        'is_24h' => 'boolean',
        'working_hours' => 'array',
        'is_published' => 'boolean',
        'last_activity_at' => 'datetime',
    ];

    public function branches()
    {
        return $this->hasMany(PharmacyBranch::class);
    }

    public function users()
    {
        return $this->hasMany(User::class);
    }

    public function owner()
    {
        return $this->belongsTo(User::class, 'owner_user_id');
    }

    public function defaultBranch()
    {
        return $this->hasOne(PharmacyBranch::class)->oldestOfMany();
    }

    public function sales()
    {
        return $this->hasMany(Sale::class);
    }

    public function stockBatches()
    {
        return $this->hasMany(StockBatch::class);
    }

    public function expenses()
    {
        return $this->hasMany(Expense::class);
    }

    public function shifts()
    {
        return $this->hasMany(Shift::class);
    }

    public function suppliers()
    {
        return $this->hasMany(Supplier::class);
    }

    public function setting(string $key, $default = null)
    {
        $settings = $this->settings ?? [];

        return $settings[$key] ?? $default;
    }

    public function ensureDefaultBranch(): PharmacyBranch
    {
        return $this->branches()->firstOrCreate([], [
            'name' => $this->name,
            'address' => $this->address,
            'phone' => $this->phone,
            'is_published' => false,
        ]);
    }
}
