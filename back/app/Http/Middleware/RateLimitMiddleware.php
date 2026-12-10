<?php

namespace App\Http\Middleware;

use App\Models\ApiClient;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Symfony\Component\HttpFoundation\Response;

class RateLimitMiddleware
{
    public function handle(Request $request, Closure $next): Response
    {
        $key = $request->header('X-API-Key');

        if (! $key) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $client = ApiClient::where('key', $key)->first();

        if (! $client) {
            return response()->json(['message' => 'Unauthorized'], 401);
        }

        $rateLimit = $client->rate_limit ?? 60;
        $limiterKey = "apikey:{$key}";

        if (RateLimiter::tooManyAttempts($limiterKey, $rateLimit)) {
            $retryAfter = RateLimiter::availableIn($limiterKey);

            return response()->json([
                'message' => 'Too Many Requests',
                'retry_after' => $retryAfter,
            ], 429)->header('Retry-After', $retryAfter);
        }

        RateLimiter::hit($limiterKey, 60);

        $response = $next($request);

        $response->headers->set('X-RateLimit-Limit', $rateLimit);
        $response->headers->set('X-RateLimit-Remaining', RateLimiter::remaining($limiterKey, $rateLimit));
        $response->headers->set('X-RateLimit-Reset', RateLimiter::availableIn($limiterKey));

        return $response;
    }
}
