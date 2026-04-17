<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CancelOrderRequest;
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
        $orders = $request->user()
            ->orders()
            ->withCount('items')
            ->when($request->filled('status'), fn($q) => $q->where('status', $request->status))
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

    public function show(string $orderNumber, Request $request)
    {
        $order = $request->user()
            ->orders()
            ->where('order_number', $orderNumber)
            ->with(['items.product.primaryImage', 'address', 'statusHistories.changedByUser', 'user'])
            ->firstOrFail();

        return $this->success(new OrderDetailResource($order));
    }

    public function cancel(string $orderNumber, CancelOrderRequest $request)
    {
        $order = $request->user()
            ->orders()
            ->where('order_number', $orderNumber)
            ->firstOrFail();

        if (!in_array($order->status, ['pending', 'confirmed'])) {
            return $this->error('This order cannot be cancelled', 400);
        }

        $order->update([
            'status' => 'cancelled',
            'cancelled_at' => now(),
            'cancelled_reason' => $request->reason,
        ]);

        // Restore stock
        foreach ($order->items as $item) {
            if ($item->product) {
                $item->product->increment('stock_quantity', $item->quantity);
                $item->product->decrement('sold_count', $item->quantity);
            }
        }

        OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => 'cancelled',
            'comment' => $request->reason,
            'changed_by' => $request->user()->id,
        ]);

        $order->load(['items.product', 'address', 'statusHistories.changedByUser']);

        return $this->success(new OrderDetailResource($order), 'Order cancelled successfully');
    }

    public function track(string $orderNumber, Request $request)
    {
        $order = $request->user()
            ->orders()
            ->where('order_number', $orderNumber)
            ->with('statusHistories.changedByUser')
            ->firstOrFail();

        $histories = $order->statusHistories->map(fn($h) => [
            'status' => $h->status,
            'comment' => $h->comment,
            'changed_by' => $h->changedByUser?->full_name,
            'created_at' => $h->created_at?->toISOString(),
        ]);

        return $this->success([
            'order_number' => $order->order_number,
            'current_status' => $order->status,
            'tracking_number' => $order->tracking_number,
            'history' => $histories,
        ], 'Order tracking retrieved');
    }
}
