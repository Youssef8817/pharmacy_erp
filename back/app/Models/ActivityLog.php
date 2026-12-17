<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ActivityLog extends Model
{
    use HasFactory;

    protected $fillable = ['pharmacy_id', 'user_id', 'action', 'subject_type', 'subject_id', 'details', 'ip_address'];

    protected $casts = [
        'details' => 'array',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function pharmacy()
    {
        return $this->belongsTo(Pharmacy::class);
    }

    public static function record(?int $pharmacyId, ?int $userId, string $action, ?string $subjectType = null, $subjectId = null, ?array $details = null): void
    {
        static::create([
            'pharmacy_id' => $pharmacyId,
            'user_id' => $userId,
            'action' => $action,
            'subject_type' => $subjectType,
            'subject_id' => $subjectId ? (int) $subjectId : null,
            'details' => $details,
            'ip_address' => request()->ip(),
        ]);
    }
}
