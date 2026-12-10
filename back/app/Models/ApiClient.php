<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ApiClient extends Model
{
    use HasFactory;

    protected $fillable = ['key', 'consumer_name', 'rate_limit'];

    // ApiClient is global (not tenant-scoped)
}
