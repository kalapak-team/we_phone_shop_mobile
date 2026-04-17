<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\BannerResource;
use App\Http\Traits\ApiResponse;
use App\Models\Banner;
use Illuminate\Http\Request;

class BannerController extends Controller
{
    use ApiResponse;

    public function index()
    {
        $banners = Banner::active()
            ->current()
            ->ordered()
            ->get();

        return $this->success(BannerResource::collection($banners), 'Banners retrieved successfully');
    }
}
