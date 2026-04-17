<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\CategoryResource;
use App\Http\Traits\ApiResponse;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CategoryController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $query = Category::query()
            ->withCount('products')
            ->when($request->filled('search'), fn($q) => $q->where('name', 'like', "%{$request->search}%"))
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')));

        if ($request->boolean('tree', false)) {
            $categories = $query->root()
                ->with(['children' => fn($q) => $q->ordered()->withCount('products')])
                ->ordered()
                ->get();
        } else {
            $categories = $query->ordered()->paginate($request->input('per_page', 15));

            return $this->success(
                CategoryResource::collection($categories),
                'Categories retrieved successfully',
                200,
                [
                    'current_page' => $categories->currentPage(),
                    'last_page' => $categories->lastPage(),
                    'per_page' => $categories->perPage(),
                    'total' => $categories->total(),
                ]
            );
        }

        return $this->success(CategoryResource::collection($categories), 'Categories retrieved successfully');
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'parent_id' => ['nullable', 'uuid', 'exists:categories,id'],
            'icon' => ['nullable', 'string', 'max:255'],
            'image' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
        ]);

        $category = Category::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'parent_id' => $request->parent_id,
            'icon' => $request->icon,
            'image' => $request->image,
            'description' => $request->description,
            'is_active' => $request->boolean('is_active', true),
            'sort_order' => $request->input('sort_order', 0),
        ]);

        return $this->success(new CategoryResource($category), 'Category created successfully', 201);
    }

    public function show(Category $category)
    {
        $category->load(['children' => fn($q) => $q->ordered(), 'parent'])
            ->loadCount('products');

        return $this->success(new CategoryResource($category));
    }

    public function update(Request $request, Category $category)
    {
        $request->validate([
            'name' => ['sometimes', 'string', 'max:255'],
            'parent_id' => ['nullable', 'uuid', 'exists:categories,id'],
            'icon' => ['nullable', 'string', 'max:255'],
            'image' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
        ]);

        $data = $request->only(['name', 'parent_id', 'icon', 'image', 'description', 'is_active', 'sort_order']);

        if ($request->filled('name')) {
            $data['slug'] = Str::slug($request->name);
        }

        if ($request->parent_id === $category->id) {
            return $this->error('A category cannot be its own parent', 400);
        }

        $category->update($data);

        return $this->success(new CategoryResource($category->fresh()), 'Category updated successfully');
    }

    public function destroy(Category $category)
    {
        if ($category->children()->count() > 0) {
            return $this->error('Cannot delete category with subcategories', 400);
        }

        if ($category->products()->count() > 0) {
            return $this->error('Cannot delete category with existing products', 400);
        }

        $category->delete();

        return $this->success(null, 'Category deleted successfully');
    }
}
