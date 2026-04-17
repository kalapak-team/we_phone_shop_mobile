<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ProductDetailResource;
use App\Http\Resources\V1\ProductResource;
use App\Http\Traits\ApiResponse;
use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $query = Product::active()
            ->with(['brand', 'category', 'primaryImage']);

        if ($request->filled('brand_id')) {
            $query->where('brand_id', $request->brand_id);
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('short_description', 'like', "%{$search}%");
            });
        }

        if ($request->filled('min_price')) {
            $query->where('price', '>=', $request->min_price);
        }

        if ($request->filled('max_price')) {
            $query->where('price', '<=', $request->max_price);
        }

        if ($request->filled('is_featured')) {
            $query->where('is_featured', $request->boolean('is_featured'));
        }

        $sortField = $request->input('sort_by', 'created_at');
        $sortDir = $request->input('sort_dir', 'desc');
        $allowedSorts = ['name', 'price', 'created_at', 'rating', 'sold_count'];

        if (in_array($sortField, $allowedSorts)) {
            $query->orderBy($sortField, $sortDir === 'asc' ? 'asc' : 'desc');
        }

        $products = $query->paginate($request->input('per_page', 15));

        return $this->success(
            ProductResource::collection($products),
            'Products retrieved successfully',
            200,
            [
                'current_page' => $products->currentPage(),
                'last_page' => $products->lastPage(),
                'per_page' => $products->perPage(),
                'total' => $products->total(),
            ]
        );
    }

    public function show(string $slug)
    {
        $product = Product::where('slug', $slug)
            ->with(['brand', 'category', 'images', 'variants'])
            ->firstOrFail();

        $product->increment('view_count');

        return $this->success(new ProductDetailResource($product));
    }

    public function featured(Request $request)
    {
        $products = Product::active()
            ->featured()
            ->with(['brand', 'category', 'primaryImage'])
            ->limit($request->input('limit', 10))
            ->latest()
            ->get();

        return $this->success(ProductResource::collection($products), 'Featured products retrieved successfully');
    }

    public function search(Request $request)
    {
        $request->validate(['query' => 'required|string|min:2']);

        $search = $request->query('query');

        $products = Product::active()
            ->with(['brand', 'category', 'primaryImage'])
            ->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('short_description', 'like', "%{$search}%")
                    ->orWhere('sku', 'like', "%{$search}%");
            })
            ->paginate($request->input('per_page', 15));

        return $this->success(
            ProductResource::collection($products),
            'Search results',
            200,
            [
                'current_page' => $products->currentPage(),
                'last_page' => $products->lastPage(),
                'per_page' => $products->perPage(),
                'total' => $products->total(),
            ]
        );
    }
}
