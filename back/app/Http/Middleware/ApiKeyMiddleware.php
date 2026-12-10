<?php

namespace App\Http\Middleware;

use App\Models\ApiClient;
use Closure;

class ApiKeyMiddleware
{
    public function handle($request, Closure $next)
    {
        $key = $request->header('X-API-Key');
        if (! $key || ! ApiClient::where('key', $key)->exists()) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        return $next($request);
    }
}
