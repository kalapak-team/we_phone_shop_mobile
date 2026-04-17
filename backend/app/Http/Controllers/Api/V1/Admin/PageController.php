<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\PageResource;
use App\Http\Traits\ApiResponse;
use App\Models\Page;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class PageController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $pages = Page::query()
            ->when($request->has('is_active'), fn($q) => $q->where('is_active', $request->boolean('is_active')))
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            PageResource::collection($pages),
            'Pages retrieved successfully',
            200,
            [
                'current_page' => $pages->currentPage(),
                'last_page' => $pages->lastPage(),
                'per_page' => $pages->perPage(),
                'total' => $pages->total(),
            ]
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'content' => ['required', 'string'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $page = Page::create([
            'title' => $request->title,
            'slug' => Str::slug($request->title),
            'content' => $request->content,
            'is_active' => $request->boolean('is_active', true),
        ]);

        return $this->success(new PageResource($page), 'Page created successfully', 201);
    }

    public function show(Page $page)
    {
        return $this->success(new PageResource($page));
    }

    public function update(Request $request, Page $page)
    {
        $request->validate([
            'title' => ['sometimes', 'string', 'max:255'],
            'content' => ['sometimes', 'string'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $data = $request->only(['title', 'content', 'is_active']);

        if ($request->filled('title')) {
            $data['slug'] = Str::slug($request->title);
        }

        $page->update($data);

        return $this->success(new PageResource($page->fresh()), 'Page updated successfully');
    }

    public function destroy(Page $page)
    {
        $page->delete();

        return $this->success(null, 'Page deleted successfully');
    }
}
