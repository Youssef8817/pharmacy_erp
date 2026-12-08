<?php
namespace App\Http\Middleware;
use Closure;
use App\Models\ApiClient;
class ApiKeyMiddleware {
    public function handle($request, Closure $next) {
        $key = $request->header('X-API-Key');
        if (!$key || !ApiClient::where('key',$key)->exists()) return response()->json(['message'=>'Unauthorized'],401);
        return $next($request);
    }
}
