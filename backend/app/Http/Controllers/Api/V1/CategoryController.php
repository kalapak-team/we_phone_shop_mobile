<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\CategoryResource;
use App\Http\Traits\ApiResponse;
use App\Models\Category;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $query = Category::active()->ordered();

        if ($request->boolean('tree', true)) {
            $categories = $query->root()
                ->with(['children' => fn($q) => $q->active()->ordered()->withCount('products')])
                ->withCount('products')
                ->get();
        } else {
            $categories = $query->withCount('products')->get();
        }

        return $this->success(CategoryResource::collection($categories), 'Categories retrieved successfully');
    }

    public function show(Category $category)
    {
        $category->load(['children' => fn($q) => $q->active()->ordered()])
            ->loadCount('products');

        return $this->success(new CategoryResource($category));
    }
}
