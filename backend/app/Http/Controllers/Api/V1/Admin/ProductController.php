<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ProductDetailResource;
use App\Http\Resources\V1\ProductResource;
use App\Http\Traits\ApiResponse;
use App\Models\Product;
use App\Models\ProductImage;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class ProductController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $products = Product::query()
            ->with(['brand', 'category', 'primaryImage'])
            ->when($request->filled('search'), function ($q) use ($request) {
                $search = $request->search;
                $q->where(fn($q2) => $q2->where('name', 'like', "%{$search}%")->orWhere('sku', 'like', "%{$search}%"));
            })
            ->when($request->filled('brand_id'), fn($q) => $q->where('brand_id', $request->brand_id))
            ->when($request->filled('category_id'), fn($q) => $q->where('category_id', $request->category_id))
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->when($request->has('is_featured'), fn($q) => $q->where('is_featured', $request->boolean('is_featured')))
            ->when($request->filled('low_stock'), fn($q) => $q->lowStock())
            ->latest()
            ->paginate($request->input('per_page', 15));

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

    public function store(Request $request)
    {
        $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'short_description' => ['nullable', 'string', 'max:500'],
            'brand_id' => ['required', 'uuid', 'exists:brands,id'],
            'category_id' => ['required', 'uuid', 'exists:categories,id'],
            'price' => ['required', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'cost_price' => ['nullable', 'numeric', 'min:0'],
            'stock_quantity' => ['required', 'integer', 'min:0'],
            'low_stock_threshold' => ['nullable', 'integer', 'min:0'],
            'sku' => ['nullable', 'string', 'max:100', 'unique:products,sku'],
            'barcode' => ['nullable', 'string', 'max:100'],
            'weight' => ['nullable', 'numeric', 'min:0'],
            'specs' => ['nullable', 'array'],
            'is_featured' => ['nullable', 'boolean'],
            'is_active' => ['nullable', 'boolean'],
            'images' => ['nullable', 'array'],
            'images.*.image_url' => ['required', 'string'],
            'images.*.is_primary' => ['nullable', 'boolean'],
            'images.*.sort_order' => ['nullable', 'integer'],
            'variants' => ['nullable', 'array'],
            'variants.*.name' => ['required', 'string', 'max:255'],
            'variants.*.sku' => ['nullable', 'string', 'max:100'],
            'variants.*.price' => ['required', 'numeric', 'min:0'],
            'variants.*.stock_quantity' => ['required', 'integer', 'min:0'],
            'variants.*.color' => ['nullable', 'string', 'max:50'],
            'variants.*.storage' => ['nullable', 'string', 'max:50'],
            'variants.*.ram' => ['nullable', 'string', 'max:50'],
        ]);

        $product = Product::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name) . '-' . Str::random(5),
            'description' => $request->description,
            'short_description' => $request->short_description,
            'brand_id' => $request->brand_id,
            'category_id' => $request->category_id,
            'price' => $request->price,
            'original_price' => $request->original_price,
            'cost_price' => $request->cost_price,
            'stock_quantity' => $request->stock_quantity,
            'low_stock_threshold' => $request->input('low_stock_threshold', 5),
            'sku' => $request->sku,
            'barcode' => $request->barcode,
            'weight' => $request->weight,
            'specs' => $request->specs,
            'is_featured' => $request->boolean('is_featured', false),
            'is_active' => $request->boolean('is_active', true),
        ]);

        if ($request->filled('images')) {
            foreach ($request->images as $index => $image) {
                $product->images()->create([
                    'image_url' => $image['image_url'],
                    'is_primary' => $image['is_primary'] ?? ($index === 0),
                    'sort_order' => $image['sort_order'] ?? $index,
                ]);
            }
        }

        if ($request->filled('variants')) {
            foreach ($request->variants as $variant) {
                $product->variants()->create($variant);
            }
        }

        $product->load(['brand', 'category', 'images', 'variants']);

        return $this->success(new ProductDetailResource($product), 'Product created successfully', 201);
    }

    public function show(Product $product)
    {
        $product->load(['brand', 'category', 'images', 'variants']);

        return $this->success(new ProductDetailResource($product));
    }

    public function update(Request $request, Product $product)
    {
        $request->validate([
            'name' => ['sometimes', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'short_description' => ['nullable', 'string', 'max:500'],
            'brand_id' => ['sometimes', 'uuid', 'exists:brands,id'],
            'category_id' => ['sometimes', 'uuid', 'exists:categories,id'],
            'price' => ['sometimes', 'numeric', 'min:0'],
            'original_price' => ['nullable', 'numeric', 'min:0'],
            'cost_price' => ['nullable', 'numeric', 'min:0'],
            'stock_quantity' => ['sometimes', 'integer', 'min:0'],
            'low_stock_threshold' => ['nullable', 'integer', 'min:0'],
            'sku' => ['nullable', 'string', 'max:100', 'unique:products,sku,' . $product->id],
            'barcode' => ['nullable', 'string', 'max:100'],
            'weight' => ['nullable', 'numeric', 'min:0'],
            'specs' => ['nullable', 'array'],
            'is_featured' => ['nullable', 'boolean'],
            'is_active' => ['nullable', 'boolean'],
            'images' => ['nullable', 'array'],
            'images.*.id' => ['nullable', 'uuid'],
            'images.*.image_url' => ['required', 'string'],
            'images.*.is_primary' => ['nullable', 'boolean'],
            'images.*.sort_order' => ['nullable', 'integer'],
            'variants' => ['nullable', 'array'],
            'variants.*.id' => ['nullable', 'uuid'],
            'variants.*.name' => ['required', 'string', 'max:255'],
            'variants.*.sku' => ['nullable', 'string', 'max:100'],
            'variants.*.price' => ['required', 'numeric', 'min:0'],
            'variants.*.stock_quantity' => ['required', 'integer', 'min:0'],
            'variants.*.color' => ['nullable', 'string', 'max:50'],
            'variants.*.storage' => ['nullable', 'string', 'max:50'],
            'variants.*.ram' => ['nullable', 'string', 'max:50'],
        ]);

        $data = $request->only([
            'name',
            'description',
            'short_description',
            'brand_id',
            'category_id',
            'price',
            'original_price',
            'cost_price',
            'stock_quantity',
            'low_stock_threshold',
            'sku',
            'barcode',
            'weight',
            'specs',
            'is_featured',
            'is_active',
        ]);

        if ($request->filled('name') && $request->name !== $product->name) {
            $data['slug'] = Str::slug($request->name) . '-' . Str::random(5);
        }

        $product->update($data);

        if ($request->has('images')) {
            $keepIds = collect($request->images)->pluck('id')->filter()->toArray();
            $product->images()->whereNotIn('id', $keepIds)->delete();

            foreach ($request->images as $index => $imageData) {
                if (!empty($imageData['id'])) {
                    $product->images()->where('id', $imageData['id'])->update([
                        'image_url' => $imageData['image_url'],
                        'is_primary' => $imageData['is_primary'] ?? false,
                        'sort_order' => $imageData['sort_order'] ?? $index,
                    ]);
                } else {
                    $product->images()->create([
                        'image_url' => $imageData['image_url'],
                        'is_primary' => $imageData['is_primary'] ?? false,
                        'sort_order' => $imageData['sort_order'] ?? $index,
                    ]);
                }
            }
        }

        if ($request->has('variants')) {
            $keepIds = collect($request->variants)->pluck('id')->filter()->toArray();
            $product->variants()->whereNotIn('id', $keepIds)->delete();

            foreach ($request->variants as $variantData) {
                if (!empty($variantData['id'])) {
                    $product->variants()->where('id', $variantData['id'])->update(
                        collect($variantData)->except('id')->toArray()
                    );
                } else {
                    $product->variants()->create($variantData);
                }
            }
        }

        $product->load(['brand', 'category', 'images', 'variants']);

        return $this->success(new ProductDetailResource($product), 'Product updated successfully');
    }

    public function destroy(Product $product)
    {
        $product->images()->delete();
        $product->variants()->delete();
        $product->delete();

        return $this->success(null, 'Product deleted successfully');
    }
}
