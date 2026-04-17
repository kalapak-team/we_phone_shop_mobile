<?php

namespace App\Http\Resources\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'short_description' => $this->short_description,
            'price' => $this->price,
            'original_price' => $this->original_price,
            'stock_quantity' => $this->stock_quantity,
            'is_featured' => $this->is_featured,
            'is_active' => $this->is_active,
            'rating' => $this->rating,
            'review_count' => $this->review_count,
            'sold_count' => $this->sold_count,
            'brand' => new BrandResource($this->whenLoaded('brand')),
            'category' => new CategoryResource($this->whenLoaded('category')),
            'thumbnail' => $this->whenLoaded('primaryImage', fn() => $this->primaryImage?->image_url),
            'description' => $this->description,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
