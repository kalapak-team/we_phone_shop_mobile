<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ProductResource;
use App\Http\Traits\ApiResponse;
use App\Models\Wishlist;
use Illuminate\Http\Request;

class WishlistController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $wishlists = $request->user()
            ->wishlists()
            ->with('product.primaryImage', 'product.brand', 'product.category')
            ->latest()
            ->paginate($request->input('per_page', 15));

        $products = $wishlists->through(fn($w) => $w->product);

        return $this->success(
            ProductResource::collection($products),
            'Wishlist retrieved successfully',
            200,
            [
                'current_page' => $wishlists->currentPage(),
                'last_page' => $wishlists->lastPage(),
                'per_page' => $wishlists->perPage(),
                'total' => $wishlists->total(),
            ]
        );
    }

    public function toggle(string $productId, Request $request)
    {
        $user = $request->user();
        $existing = $user->wishlists()->where('product_id', $productId)->first();

        if ($existing) {
            $existing->delete();
            return $this->success(['wishlisted' => false], 'Removed from wishlist');
        }

        $user->wishlists()->create(['product_id' => $productId]);
        return $this->success(['wishlisted' => true], 'Added to wishlist');
    }

    public function clear(Request $request)
    {
        $request->user()->wishlists()->delete();

        return $this->success(null, 'Wishlist cleared');
    }
}
