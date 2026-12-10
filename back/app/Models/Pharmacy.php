<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Pharmacy extends Model
{
    use HasFactory;

    protected $fillable = ['name', 'address', 'lat', 'lng', 'phone', 'is_24h', 'working_hours', 'is_published', 'last_activity_at'];

    protected $casts = [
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
}
