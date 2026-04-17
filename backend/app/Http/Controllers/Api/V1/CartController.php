<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\AddCartItemRequest;
use App\Http\Requests\Api\V1\ApplyCouponRequest;
use App\Http\Requests\Api\V1\UpdateCartItemRequest;
use App\Http\Resources\V1\CartResource;
use App\Http\Traits\ApiResponse;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Coupon;
use App\Models\Product;
use Illuminate\Http\Request;

class CartController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Cart retrieved successfully');
    }

    public function addItem(AddCartItemRequest $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $product = Product::findOrFail($request->product_id);

        $existingItem = $cart->items()
            ->where('product_id', $request->product_id)
            ->where('variant_id', $request->variant_id)
            ->first();

        if ($existingItem) {
            $newQuantity = $existingItem->quantity + $request->quantity;
            if ($newQuantity > $product->stock_quantity) {
                return $this->error('Insufficient stock', 400);
            }
            $existingItem->update(['quantity' => $newQuantity]);
        } else {
            if ($request->quantity > $product->stock_quantity) {
                return $this->error('Insufficient stock', 400);
            }

            $price = $product->price;
            if ($request->variant_id) {
                $variant = $product->variants()->find($request->variant_id);
                if ($variant) {
                    $price = $variant->price;
                }
            }

            $cart->items()->create([
                'product_id' => $request->product_id,
                'variant_id' => $request->variant_id,
                'quantity' => $request->quantity,
                'price' => $price,
            ]);
        }

        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Item added to cart');
    }

    public function updateItem(string $id, UpdateCartItemRequest $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $item = $cart->items()->findOrFail($id);

        $product = $item->product;
        if ($request->quantity > $product->stock_quantity) {
            return $this->error('Insufficient stock', 400);
        }

        $item->update(['quantity' => $request->quantity]);

        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Cart item updated');
    }

    public function removeItem(string $id, Request $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $cart->items()->findOrFail($id)->delete();

        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Item removed from cart');
    }

    public function clear(Request $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $cart->items()->delete();
        $cart->update(['coupon_id' => null]);

        return $this->success(null, 'Cart cleared');
    }

    public function applyCoupon(ApplyCouponRequest $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $coupon = Coupon::valid()->where('code', $request->code)->first();

        if (!$coupon) {
            return $this->error('Invalid or expired coupon', 400);
        }

        $subtotal = $cart->items->sum(fn($item) => $item->price * $item->quantity);

        if ($coupon->min_order && $subtotal < $coupon->min_order) {
            return $this->error("Minimum order amount is {$coupon->min_order}", 400);
        }

        $cart->update(['coupon_id' => $coupon->id]);

        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Coupon applied successfully');
    }

    public function removeCoupon(Request $request)
    {
        $cart = $this->getOrCreateCart($request->user());
        $cart->update(['coupon_id' => null]);

        $cart->load(['items.product.primaryImage', 'items.variant', 'coupon'])
            ->loadCount('items');

        return $this->success(new CartResource($cart), 'Coupon removed');
    }

    private function getOrCreateCart($user): Cart
    {
        return Cart::firstOrCreate(['user_id' => $user->id]);
    }
}
