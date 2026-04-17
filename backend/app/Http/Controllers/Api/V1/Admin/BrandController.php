<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\BrandResource;
use App\Http\Traits\ApiResponse;
use App\Models\Brand;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class BrandController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $brands = Brand::query()
            ->withCount('products')
            ->when($request->filled('search'), fn($q) => $q->where('name', 'like', "%{$request->search}%"))
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->ordered()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            BrandResource::collection($brands),
            'Brands retrieved successfully',
            200,
            [
                'current_page' => $brands->currentPage(),
                'last_page' => $brands->lastPage(),
                'per_page' => $brands->perPage(),
                'total' => $brands->total(),
            ]
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => ['required', 'string', 'max:255', 'unique:brands,name'],
            'logo' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
        ]);

        $brand = Brand::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'logo' => $request->logo,
            'description' => $request->description,
            'is_active' => $request->boolean('is_active', true),
            'sort_order' => $request->input('sort_order', 0),
        ]);

        return $this->success(new BrandResource($brand), 'Brand created successfully', 201);
    }

    public function show(Brand $brand)
    {
        $brand->loadCount('products');

        return $this->success(new BrandResource($brand));
    }

    public function update(Request $request, Brand $brand)
    {
        $request->validate([
            'name' => ['sometimes', 'string', 'max:255', 'unique:brands,name,' . $brand->id],
            'logo' => ['nullable', 'string', 'max:500'],
            'description' => ['nullable', 'string'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
        ]);

        $data = $request->only(['name', 'logo', 'description', 'is_active', 'sort_order']);

        if ($request->filled('name')) {
            $data['slug'] = Str::slug($request->name);
        }

        $brand->update($data);

        return $this->success(new BrandResource($brand->fresh()), 'Brand updated successfully');
    }

    public function destroy(Brand $brand)
    {
        if ($brand->products()->count() > 0) {
            return $this->error('Cannot delete brand with existing products', 400);
        }

        $brand->delete();

        return $this->success(null, 'Brand deleted successfully');
    }
}
