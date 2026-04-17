<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CheckoutRequest;
use App\Http\Resources\V1\OrderDetailResource;
use App\Http\Traits\ApiResponse;
use App\Models\Cart;
use App\Models\Order;
use App\Models\OrderStatusHistory;
use App\Services\BakongKhqrService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CheckoutController extends Controller
{
    use ApiResponse;

    public function __construct(
        private BakongKhqrService $bakongService,
    ) {
    }

    public function checkout(CheckoutRequest $request)
    {
        $user = $request->user();
        $cart = Cart::where('user_id', $user->id)->with(['items.product', 'items.variant', 'coupon'])->first();

        if (!$cart || $cart->items->isEmpty()) {
            return $this->error('Cart is empty', 400);
        }

        // Validate stock
        foreach ($cart->items as $item) {
            if ($item->quantity > $item->product->stock_quantity) {
                return $this->error("Insufficient stock for {$item->product->name}", 400);
            }
        }

        return DB::transaction(function () use ($request, $user, $cart) {
            $subtotal = $cart->items->sum(fn($item) => $item->price * $item->quantity);
            $discount = 0;

            if ($cart->coupon) {
                if ($cart->coupon->type === 'percentage') {
                    $discount = $subtotal * ($cart->coupon->value / 100);
                    if ($cart->coupon->max_discount) {
                        $discount = min($discount, $cart->coupon->max_discount);
                    }
                } else {
                    $discount = $cart->coupon->value;
                }
                $cart->coupon->increment('used_count');
            }

            $shippingFee = 0;
            $tax = 0;
            $total = $subtotal - $discount + $shippingFee + $tax;

            $order = Order::create([
                'user_id' => $user->id,
                'order_number' => 'ORD-' . strtoupper(Str::random(8)),
                'address_id' => $request->address_id,
                'coupon_id' => $cart->coupon_id,
                'subtotal' => $subtotal,
                'discount' => $discount,
                'shipping_fee' => $shippingFee,
                'tax' => $tax,
                'total' => $total,
                'status' => 'pending',
                'payment_status' => 'pending',
                'payment_method' => $request->payment_method,
                'shipping_method' => $request->shipping_method,
                'notes' => $request->notes,
            ]);

            foreach ($cart->items as $item) {
                $order->items()->create([
                    'product_id' => $item->product_id,
                    'variant_id' => $item->variant_id,
                    'product_name' => $item->product->name,
                    'product_price' => $item->price,
                    'quantity' => $item->quantity,
                    'total' => $item->price * $item->quantity,
                ]);

                $item->product->decrement('stock_quantity', $item->quantity);
                $item->product->increment('sold_count', $item->quantity);
            }

            OrderStatusHistory::create([
                'order_id' => $order->id,
                'status' => 'pending',
                'comment' => 'Order placed',
                'changed_by' => $user->id,
            ]);

            // Clear cart
            $cart->items()->delete();
            $cart->update(['coupon_id' => null]);

            $order->load(['items.product', 'address', 'statusHistories.changedByUser']);

            $response = [
                'order' => new OrderDetailResource($order),
            ];

            // If Bakong payment, auto-generate KHQR
            if ($request->payment_method === 'bakong') {
                try {
                    $khqrData = $this->bakongService->generateKhqr(
                        (float) $order->total,
                        $order->order_number,
                    );

                    \App\Models\Payment::create([
                        'order_id' => $order->id,
                        'payment_method' => 'bakong',
                        'amount' => $order->total,
                        'status' => 'pending',
                        'metadata' => [
                            'md5' => $khqrData['md5'],
                            'qr_code' => $khqrData['qr_code'],
                            'deeplink' => $khqrData['deeplink'],
                            'expires_at' => $khqrData['expires_at'],
                        ],
                    ]);

                    $response['khqr'] = [
                        'qr_code' => $khqrData['qr_code'],
                        'deeplink' => $khqrData['deeplink'],
                        'md5' => $khqrData['md5'],
                        'expires_at' => $khqrData['expires_at'],
                        'amount' => $khqrData['amount'],
                        'currency' => $khqrData['currency'],
                        'merchant_name' => $khqrData['merchant_name'],
                    ];
                } catch (\Exception $e) {
                    \Illuminate\Support\Facades\Log::error('KHQR generation in checkout failed', [
                        'order' => $order->order_number,
                        'error' => $e->getMessage(),
                    ]);
                    // Order is still created, KHQR can be generated later
                    $response['khqr'] = null;
                    $response['khqr_error'] = 'QR code generation failed. You can retry from order details.';
                }
            }

            return $this->success($response, 'Order placed successfully', 201);
        });
    }
}
