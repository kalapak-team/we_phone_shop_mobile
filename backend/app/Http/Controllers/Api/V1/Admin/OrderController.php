<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateOrderStatusRequest;
use App\Http\Resources\V1\OrderDetailResource;
use App\Http\Resources\V1\OrderResource;
use App\Http\Traits\ApiResponse;
use App\Models\Order;
use App\Models\OrderStatusHistory;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $orders = Order::query()
            ->with('user')
            ->withCount('items')
            ->when($request->filled('status'), fn($q) => $q->where('status', $request->status))
            ->when($request->filled('payment_status'), fn($q) => $q->where('payment_status', $request->payment_status))
            ->when($request->filled('search'), function ($q) use ($request) {
                $search = $request->search;
                $q->where(
                    fn($q2) => $q2->where('order_number', 'like', "%{$search}%")
                        ->orWhereHas('user', fn($q3) => $q3->where('full_name', 'like', "%{$search}%")->orWhere('email', 'like', "%{$search}%"))
                );
            })
            ->when($request->filled('from_date'), fn($q) => $q->whereDate('created_at', '>=', $request->from_date))
            ->when($request->filled('to_date'), fn($q) => $q->whereDate('created_at', '<=', $request->to_date))
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            OrderResource::collection($orders),
            'Orders retrieved successfully',
            200,
            [
                'current_page' => $orders->currentPage(),
                'last_page' => $orders->lastPage(),
                'per_page' => $orders->perPage(),
                'total' => $orders->total(),
            ]
        );
    }

    public function show(string $orderNumber)
    {
        $order = Order::where('order_number', $orderNumber)
            ->with(['user', 'items.product.primaryImage', 'address', 'statusHistories.changedByUser', 'coupon'])
            ->firstOrFail();

        return $this->success(new OrderDetailResource($order));
    }

    public function updateStatus(string $orderNumber, UpdateOrderStatusRequest $request)
    {
        $order = Order::where('order_number', $orderNumber)->firstOrFail();

        $data = ['status' => $request->status];

        if ($request->filled('tracking_number')) {
            $data['tracking_number'] = $request->tracking_number;
        }

        if ($request->status === 'delivered') {
            $data['delivered_at'] = now();
            $data['payment_status'] = 'paid';
        }

        if ($request->status === 'cancelled') {
            $data['cancelled_at'] = now();
            $data['cancelled_reason'] = $request->comment;

            // Restore stock
            foreach ($order->items as $item) {
                if ($item->product) {
                    $item->product->increment('stock_quantity', $item->quantity);
                    $item->product->decrement('sold_count', $item->quantity);
                }
            }
        }

        $order->update($data);

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => $request->status,
            'comment' => $request->comment,
            'changed_by' => $request->user()->id,
        ]);

        $order->load(['user', 'items.product', 'address', 'statusHistories.changedByUser']);

        return $this->success(new OrderDetailResource($order), 'Order status updated successfully');
    }
}
