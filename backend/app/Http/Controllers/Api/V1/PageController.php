<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\PageResource;
use App\Http\Traits\ApiResponse;
use App\Models\Page;

class PageController extends Controller
{
    use ApiResponse;

    public function show(string $slug)
    {
        $page = Page::active()->where('slug', $slug)->firstOrFail();

        return $this->success(new PageResource($page));
    }
}
