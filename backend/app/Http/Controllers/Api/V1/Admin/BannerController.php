<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\BannerResource;
use App\Http\Traits\ApiResponse;
use App\Models\Banner;
use Illuminate\Http\Request;

class BannerController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $banners = Banner::query()
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->ordered()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            BannerResource::collection($banners),
            'Banners retrieved successfully',
            200,
            [
                'current_page' => $banners->currentPage(),
                'last_page' => $banners->lastPage(),
                'per_page' => $banners->perPage(),
                'total' => $banners->total(),
            ]
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'subtitle' => ['nullable', 'string', 'max:500'],
            'image' => ['required', 'string', 'max:500'],
            'link' => ['nullable', 'string', 'max:500'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
            'starts_at' => ['nullable', 'date'],
            'ends_at' => ['nullable', 'date', 'after_or_equal:starts_at'],
        ]);

        $banner = Banner::create($request->only([
            'title',
            'subtitle',
            'image',
            'link',
            'is_active',
            'sort_order',
            'starts_at',
            'ends_at',
        ]));

        return $this->success(new BannerResource($banner), 'Banner created successfully', 201);
    }

    public function show(Banner $banner)
    {
        return $this->success(new BannerResource($banner));
    }

    public function update(Request $request, Banner $banner)
    {
        $request->validate([
            'title' => ['sometimes', 'string', 'max:255'],
            'subtitle' => ['nullable', 'string', 'max:500'],
            'image' => ['sometimes', 'string', 'max:500'],
            'link' => ['nullable', 'string', 'max:500'],
            'is_active' => ['nullable', 'boolean'],
            'sort_order' => ['nullable', 'integer'],
            'starts_at' => ['nullable', 'date'],
            'ends_at' => ['nullable', 'date', 'after_or_equal:starts_at'],
        ]);

        $banner->update($request->only([
            'title',
            'subtitle',
            'image',
            'link',
            'is_active',
            'sort_order',
            'starts_at',
            'ends_at',
        ]));

        return $this->success(new BannerResource($banner->fresh()), 'Banner updated successfully');
    }

    public function destroy(Banner $banner)
    {
        $banner->delete();

        return $this->success(null, 'Banner deleted successfully');
    }
}
