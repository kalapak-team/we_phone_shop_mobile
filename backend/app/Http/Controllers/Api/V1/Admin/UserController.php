<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\User;
use Illuminate\Http\Request;

class UserController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $users = User::query()
            ->when($request->filled('search'), function ($q) use ($request) {
                $search = $request->search;
                $q->where(fn($q2) => $q2
                    ->where('full_name', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%")
                    ->orWhere('phone', 'like', "%{$search}%"));
            })
            ->when($request->filled('role'), fn($q) => $q->where('role', $request->role))
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            $users->map(fn($u) => [
                'id' => $u->id,
                'full_name' => $u->full_name,
                'email' => $u->email,
                'phone' => $u->phone,
                'avatar' => $u->avatar,
                'role' => $u->role,
                'is_active' => $u->is_active,
                'is_verified' => $u->is_verified,
                'created_at' => $u->created_at?->toISOString(),
            ]),
            'Users retrieved successfully',
            200,
            [
                'current_page' => $users->currentPage(),
                'last_page' => $users->lastPage(),
                'per_page' => $users->perPage(),
                'total' => $users->total(),
            ]
        );
    }

    public function show(string $id)
    {
        $user = User::findOrFail($id);

        return $this->success([
            'id' => $user->id,
            'full_name' => $user->full_name,
            'email' => $user->email,
            'phone' => $user->phone,
            'role' => $user->role,
            'is_active' => $user->is_active,
            'is_verified' => $user->is_verified,
            'address' => $user->address,
            'city' => $user->city,
            'province' => $user->province,
            'created_at' => $user->created_at?->toISOString(),
        ]);
    }

    public function toggleActive(string $id)
    {
        $user = User::findOrFail($id);
        $user->update(['is_active' => !$user->is_active]);

        return $this->success([
            'id' => $user->id,
            'is_active' => $user->is_active,
        ], $user->is_active ? 'User activated' : 'User deactivated');
    }
}
