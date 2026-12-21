<?php

namespace App\Support;

use Carbon\Carbon;
use Illuminate\Http\Request;

class Period
{
    /** @return array{0: Carbon, 1: Carbon} */
    public static function resolve(Request $request): array
    {
        $preset = $request->query('period', 'today');

        return match ($preset) {
            'yesterday' => [now()->subDay()->startOfDay(), now()->subDay()->endOfDay()],
            '7d', 'last7', 'week' => [now()->subDays(6)->startOfDay(), now()->endOfDay()],
            '30d', 'last30' => [now()->subDays(29)->startOfDay(), now()->endOfDay()],
            'month' => [now()->startOfMonth(), now()->endOfMonth()],
            'custom' => [
                Carbon::parse($request->query('from', now()->toDateString()))->startOfDay(),
                Carbon::parse($request->query('to', now()->toDateString()))->endOfDay(),
            ],
            default => [now()->startOfDay(), now()->endOfDay()],
        };
    }
}
