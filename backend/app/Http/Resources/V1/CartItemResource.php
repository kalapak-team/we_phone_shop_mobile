<?php

namespace App\Http\Resources\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CartItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'product_id' => $this->product_id,
            'variant_id' => $this->variant_id,
            'quantity' => $this->quantity,
            'price' => $this->price,
            'total' => number_format($this->price * $this->quantity, 2, '.', ''),
            'product' => new ProductResource($this->whenLoaded('product')),
            'variant' => $this->whenLoaded('variant', fn() => $this->variant ? [
                'id' => $this->variant->id,
                'name' => $this->variant->name,
                'color' => $this->variant->color,
                'storage' => $this->variant->storage,
                'ram' => $this->variant->ram,
            ] : null),
        ];
    }
}
