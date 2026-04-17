<?php

use App\Http\Controllers\Api\V1\AddressController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BannerController;
use App\Http\Controllers\Api\V1\BrandController;
use App\Http\Controllers\Api\V1\CartController;
use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CheckoutController;
use App\Http\Controllers\Api\V1\CompareController;
use App\Http\Controllers\Api\V1\PaymentController;
use App\Http\Controllers\Api\V1\ContactController;
use App\Http\Controllers\Api\V1\DashboardController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\OrderController;
use App\Http\Controllers\Api\V1\PageController;
use App\Http\Controllers\Api\V1\ProductController;
use App\Http\Controllers\Api\V1\RepairController;
use App\Http\Controllers\Api\V1\ReviewController;
use App\Http\Controllers\Api\V1\SettingController;
use App\Http\Controllers\Api\V1\WishlistController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // ─── Public Auth ─────────────────────────────────────────────
    Route::post('auth/register', [AuthController::class, 'register']);
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('auth/reset-password', [AuthController::class, 'resetPassword']);
    Route::post('auth/social-login', [AuthController::class, 'socialLogin']);

    // ─── Public Resources ────────────────────────────────────────
    Route::get('brands', [BrandController::class, 'index']);
    Route::get('brands/{brand}', [BrandController::class, 'show']);

    Route::get('categories', [CategoryController::class, 'index']);
    Route::get('categories/{category}', [CategoryController::class, 'show']);

    Route::get('products', [ProductController::class, 'index']);
    Route::get('products/featured', [ProductController::class, 'featured']);
    Route::get('products/search', [ProductController::class, 'search']);
    Route::get('products/{slug}', [ProductController::class, 'show']);

    Route::get('banners', [BannerController::class, 'index']);

    Route::get('pages/{slug}', [PageController::class, 'show']);

    Route::get('reviews/{productId}', [ReviewController::class, 'index']);

    Route::post('contacts', [ContactController::class, 'store']);

    // Bakong Webhook (public, no auth)
    Route::post('payments/bakong/webhook', [PaymentController::class, 'webhook']);

    // ─── Authenticated ───────────────────────────────────────────
    Route::middleware('auth:sanctum')->group(function () {
        // Auth
        Route::post('auth/logout', [AuthController::class, 'logout']);
        Route::get('auth/profile', [AuthController::class, 'profile']);
        Route::put('auth/profile', [AuthController::class, 'updateProfile']);
        Route::post('auth/avatar', [AuthController::class, 'uploadAvatar']);
        Route::put('auth/change-password', [AuthController::class, 'changePassword']);
        Route::post('auth/verify-otp', [AuthController::class, 'verifyOtp']);
        Route::post('auth/resend-otp', [AuthController::class, 'resendOtp']);

        // Cart
        Route::get('cart', [CartController::class, 'index']);
        Route::post('cart/items', [CartController::class, 'addItem']);
        Route::put('cart/items/{id}', [CartController::class, 'updateItem']);
        Route::delete('cart/items/{id}', [CartController::class, 'removeItem']);
        Route::delete('cart', [CartController::class, 'clear']);
        Route::post('cart/coupon', [CartController::class, 'applyCoupon']);
        Route::delete('cart/coupon', [CartController::class, 'removeCoupon']);

        // Checkout
        Route::post('checkout', [CheckoutController::class, 'checkout']);

        // Payment
        Route::post('payments/{orderNumber}/khqr', [PaymentController::class, 'generateKhqr']);
        Route::get('payments/{orderNumber}/status', [PaymentController::class, 'checkStatus']);
        Route::post('payments/{orderNumber}/confirm', [PaymentController::class, 'confirmPayment']);

        // Orders
        Route::get('orders', [OrderController::class, 'index']);
        Route::get('orders/{orderNumber}', [OrderController::class, 'show']);
        Route::post('orders/{orderNumber}/cancel', [OrderController::class, 'cancel']);
        Route::get('orders/{orderNumber}/track', [OrderController::class, 'track']);

        // Wishlist
        Route::get('wishlist', [WishlistController::class, 'index']);
        Route::post('wishlist/{productId}', [WishlistController::class, 'toggle']);
        Route::delete('wishlist', [WishlistController::class, 'clear']);

        // Compare
        Route::get('compare', [CompareController::class, 'index']);
        Route::post('compare/{productId}', [CompareController::class, 'toggle']);
        Route::delete('compare', [CompareController::class, 'clear']);

        // Reviews
        Route::post('reviews', [ReviewController::class, 'store']);
        Route::put('reviews/{review}', [ReviewController::class, 'update']);
        Route::delete('reviews/{review}', [ReviewController::class, 'destroy']);

        // Notifications
        Route::get('notifications', [NotificationController::class, 'index']);
        Route::put('notifications/{id}/read', [NotificationController::class, 'markAsRead']);
        Route::put('notifications/read-all', [NotificationController::class, 'markAllAsRead']);
        Route::delete('notifications/{id}', [NotificationController::class, 'destroy']);

        // Repair
        Route::get('repairs', [RepairController::class, 'index']);
        Route::post('repairs', [RepairController::class, 'store']);
        Route::get('repairs/{jobNumber}', [RepairController::class, 'show']);
        Route::post('repairs/{jobNumber}/cancel', [RepairController::class, 'cancel']);

        // Addresses
        Route::apiResource('addresses', AddressController::class);
        Route::put('addresses/{address}/default', [AddressController::class, 'setDefault']);

        // ─── Admin ───────────────────────────────────────────────
        Route::prefix('admin')->middleware('role:super_admin|admin|manager')->group(function () {
            Route::get('dashboard', [DashboardController::class, 'index']);

            Route::apiResource('brands', \App\Http\Controllers\Api\V1\Admin\BrandController::class);
            Route::apiResource('categories', \App\Http\Controllers\Api\V1\Admin\CategoryController::class);
            Route::apiResource('products', \App\Http\Controllers\Api\V1\Admin\ProductController::class);
            Route::apiResource('banners', \App\Http\Controllers\Api\V1\Admin\BannerController::class);
            Route::apiResource('coupons', \App\Http\Controllers\Api\V1\Admin\CouponController::class);

            Route::get('orders', [\App\Http\Controllers\Api\V1\Admin\OrderController::class, 'index']);
            Route::get('orders/{orderNumber}', [\App\Http\Controllers\Api\V1\Admin\OrderController::class, 'show']);
            Route::put('orders/{orderNumber}/status', [\App\Http\Controllers\Api\V1\Admin\OrderController::class, 'updateStatus']);

            Route::get('repairs', [\App\Http\Controllers\Api\V1\Admin\RepairController::class, 'index']);
            Route::get('repairs/{jobNumber}', [\App\Http\Controllers\Api\V1\Admin\RepairController::class, 'show']);
            Route::put('repairs/{jobNumber}/status', [\App\Http\Controllers\Api\V1\Admin\RepairController::class, 'updateStatus']);
            Route::put('repairs/{jobNumber}/assign', [\App\Http\Controllers\Api\V1\Admin\RepairController::class, 'assign']);

            Route::apiResource('pages', \App\Http\Controllers\Api\V1\Admin\PageController::class);

            Route::get('contacts', [\App\Http\Controllers\Api\V1\Admin\ContactController::class, 'index']);
            Route::get('contacts/{contact}', [\App\Http\Controllers\Api\V1\Admin\ContactController::class, 'show']);
            Route::put('contacts/{contact}/read', [\App\Http\Controllers\Api\V1\Admin\ContactController::class, 'markRead']);

            Route::get('settings', [SettingController::class, 'index']);
            Route::put('settings', [SettingController::class, 'update']);

            // Users management
            Route::get('users', [\App\Http\Controllers\Api\V1\Admin\UserController::class, 'index']);
            Route::get('users/{id}', [\App\Http\Controllers\Api\V1\Admin\UserController::class, 'show']);
            Route::put('users/{id}/toggle-active', [\App\Http\Controllers\Api\V1\Admin\UserController::class, 'toggleActive']);
        });
    });
});
