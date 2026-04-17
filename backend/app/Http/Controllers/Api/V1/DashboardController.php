<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use ApiResponse;

    public function index(Request $request)
    {
        $totalOrders = Order::count();
        $totalRevenue = Order::where('payment_status', 'paid')->sum('total');
        $totalUsers = User::count();
        $totalProducts = Product::count();

        $recentOrders = Order::with('user')
            ->latest()
            ->limit(10)
            ->get()
            ->map(fn($o) => [
                'id' => $o->id,
                'order_number' => $o->order_number,
                'customer' => $o->user?->full_name,
                'total' => $o->total,
                'status' => $o->status,
                'payment_status' => $o->payment_status,
                'created_at' => $o->created_at?->toISOString(),
            ]);

        $topProducts = Product::orderByDesc('sold_count')
            ->limit(10)
            ->get()
            ->map(fn($p) => [
                'id' => $p->id,
                'name' => $p->name,
                'slug' => $p->slug,
                'price' => $p->price,
                'sold_count' => $p->sold_count,
                'stock_quantity' => $p->stock_quantity,
            ]);

        $pendingOrders = Order::where('status', 'pending')->count();
        $lowStockProducts = Product::lowStock()->count();

        return $this->success([
            'total_orders' => $totalOrders,
            'total_revenue' => $totalRevenue,
            'total_users' => $totalUsers,
            'total_products' => $totalProducts,
            'pending_orders' => $pendingOrders,
            'low_stock_products' => $lowStockProducts,
            'recent_orders' => $recentOrders,
            'top_products' => $topProducts,
        ], 'Dashboard data retrieved successfully');
    }
}
