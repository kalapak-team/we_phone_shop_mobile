<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\BrandResource;
use App\Http\Traits\ApiResponse;
use App\Models\Brand;
use Illuminate\Http\Request;

class BrandController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $brands = Brand::active()
            ->ordered()
            ->withCount('products')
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

    public function show(Brand $brand)
    {
        $brand->loadCount('products');

        return $this->success(new BrandResource($brand));
    }
}
