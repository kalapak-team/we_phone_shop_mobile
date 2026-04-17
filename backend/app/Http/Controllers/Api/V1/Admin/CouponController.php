<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\CouponResource;
use App\Http\Traits\ApiResponse;
use App\Models\Coupon;
use Illuminate\Http\Request;

class CouponController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $coupons = Coupon::query()
            ->when($request->filled('search'), fn($q) => $q->where('code', 'like', "%{$request->search}%"))
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            CouponResource::collection($coupons),
            'Coupons retrieved successfully',
            200,
            [
                'current_page' => $coupons->currentPage(),
                'last_page' => $coupons->lastPage(),
                'per_page' => $coupons->perPage(),
                'total' => $coupons->total(),
            ]
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'code' => ['required', 'string', 'max:50', 'unique:coupons,code'],
            'description' => ['nullable', 'string'],
            'type' => ['required', 'string', 'in:fixed,percentage'],
            'value' => ['required', 'numeric', 'min:0'],
            'min_order' => ['nullable', 'numeric', 'min:0'],
            'max_discount' => ['nullable', 'numeric', 'min:0'],
            'usage_limit' => ['nullable', 'integer', 'min:1'],
            'starts_at' => ['required', 'date'],
            'ends_at' => ['required', 'date', 'after:starts_at'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $coupon = Coupon::create(array_merge(
            $request->only(['code', 'description', 'type', 'value', 'min_order', 'max_discount', 'usage_limit', 'starts_at', 'ends_at']),
            ['is_active' => $request->boolean('is_active', true), 'used_count' => 0]
        ));

        return $this->success(new CouponResource($coupon), 'Coupon created successfully', 201);
    }

    public function show(Coupon $coupon)
    {
        return $this->success(new CouponResource($coupon));
    }

    public function update(Request $request, Coupon $coupon)
    {
        $request->validate([
            'code' => ['sometimes', 'string', 'max:50', 'unique:coupons,code,' . $coupon->id],
            'description' => ['nullable', 'string'],
            'type' => ['sometimes', 'string', 'in:fixed,percentage'],
            'value' => ['sometimes', 'numeric', 'min:0'],
            'min_order' => ['nullable', 'numeric', 'min:0'],
            'max_discount' => ['nullable', 'numeric', 'min:0'],
            'usage_limit' => ['nullable', 'integer', 'min:1'],
            'starts_at' => ['sometimes', 'date'],
            'ends_at' => ['sometimes', 'date', 'after:starts_at'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $coupon->update($request->only([
            'code',
            'description',
            'type',
            'value',
            'min_order',
            'max_discount',
            'usage_limit',
            'starts_at',
            'ends_at',
            'is_active',
        ]));

        return $this->success(new CouponResource($coupon->fresh()), 'Coupon updated successfully');
    }

    public function destroy(Coupon $coupon)
    {
        $coupon->delete();

        return $this->success(null, 'Coupon deleted successfully');
    }
}
