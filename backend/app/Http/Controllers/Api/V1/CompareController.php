<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ProductResource;
use App\Http\Traits\ApiResponse;
use Illuminate\Http\Request;

class CompareController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $compareItems = $request->user()
            ->compareItems()
            ->with('product.primaryImage', 'product.brand', 'product.category')
            ->latest()
            ->get();

        $products = $compareItems->map(fn($c) => $c->product);

        return $this->success(ProductResource::collection($products), 'Compare list retrieved');
    }

    public function toggle(string $productId, Request $request)
    {
        $user = $request->user();
        $existing = $user->compareItems()->where('product_id', $productId)->first();

        if ($existing) {
            $existing->delete();
            return $this->success(['compared' => false], 'Removed from compare');
        }

        // Limit compare items to 4
        if ($user->compareItems()->count() >= 4) {
            return $this->error('You can compare up to 4 products only', 400);
        }

        $user->compareItems()->create(['product_id' => $productId]);
        return $this->success(['compared' => true], 'Added to compare');
    }

    public function clear(Request $request)
    {
        $request->user()->compareItems()->delete();

        return $this->success(null, 'Compare list cleared');
    }
}
