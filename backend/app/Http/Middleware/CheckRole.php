<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CheckRole
{
    public function handle(Request $request, Closure $next, string $roles): Response
    {
        if (!$request->user()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthenticated',
                'data' => null,
                'errors' => null,
                'meta' => null,
            ], 401);
        }

        $allowedRoles = explode('|', $roles);

        if (!in_array($request->user()->role, $allowedRoles)) {
            return response()->json([
                'success' => false,
                'message' => 'Forbidden. Insufficient permissions.',
                'data' => null,
                'errors' => null,
                'meta' => null,
            ], 403);
        }

        return $next($request);
    }
}
