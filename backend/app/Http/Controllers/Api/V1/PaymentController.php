<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Order;
use App\Models\Payment;
use App\Services\BakongKhqrService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class PaymentController extends Controller
{
    use ApiResponse;

    public function __construct(
        private BakongKhqrService $bakongService,
    ) {
    }

    /**
     * Generate KHQR code for an order.
     */
    public function generateKhqr(Request $request, string $orderNumber)
    {
        $user = $request->user();
        $order = Order::where('order_number', $orderNumber)
            ->where('user_id', $user->id)
            ->first();

        if (!$order) {
            return $this->error('Order not found', 404);
        }

        if ($order->payment_status === 'paid') {
            return $this->error('Order is already paid', 400);
        }

        if ($order->status === 'cancelled') {
            return $this->error('Cannot pay for a cancelled order', 400);
        }

        if ($order->payment_method !== 'bakong') {
            return $this->error('This order does not use Bakong payment', 400);
        }

        try {
            $khqrData = $this->bakongService->generateKhqr(
                (float) $order->total,
                $order->order_number,
            );

            // Create or update payment record
            $payment = Payment::updateOrCreate(
                ['order_id' => $order->id, 'payment_method' => 'bakong'],
                [
                    'amount' => $order->total,
                    'status' => 'pending',
                    'metadata' => [
                        'md5' => $khqrData['md5'],
                        'qr_code' => $khqrData['qr_code'],
                        'deeplink' => $khqrData['deeplink'],
                        'expires_at' => $khqrData['expires_at'],
                    ],
                ],
            );

            return $this->success([
                'payment_id' => $payment->id,
                'qr_code' => $khqrData['qr_code'],
                'deeplink' => $khqrData['deeplink'],
                'md5' => $khqrData['md5'],
                'expires_at' => $khqrData['expires_at'],
                'amount' => $khqrData['amount'],
                'currency' => $khqrData['currency'],
                'merchant_name' => $khqrData['merchant_name'],
                'order_number' => $order->order_number,
            ], 'KHQR code generated');
        } catch (\Exception $e) {
            Log::error('KHQR generation error', [
                'order' => $orderNumber,
                'error' => $e->getMessage(),
            ]);
            return $this->error('Failed to generate payment QR code', 500);
        }
    }

    /**
     * Check payment status for an order (polling endpoint).
     */
    public function checkStatus(Request $request, string $orderNumber)
    {
        $user = $request->user();
        $order = Order::where('order_number', $orderNumber)
            ->where('user_id', $user->id)
            ->first();

        if (!$order) {
            return $this->error('Order not found', 404);
        }

        // If already paid, return immediately
        if ($order->payment_status === 'paid') {
            return $this->success([
                'payment_status' => 'paid',
                'order_status' => $order->status,
            ], 'Payment already completed');
        }

        $payment = Payment::where('order_id', $order->id)
            ->where('payment_method', 'bakong')
            ->latest()
            ->first();

        if (!$payment || empty($payment->metadata['md5'])) {
            return $this->error('No pending payment found', 404);
        }

        try {
            $result = $this->bakongService->checkPaymentStatus($payment->metadata['md5']);

            // If payment is confirmed by Bakong
            if (isset($result['status']) && $result['status'] === 'CONFIRMED') {
                $payment->update([
                    'status' => 'completed',
                    'transaction_id' => $result['transaction_id'],
                    'paid_at' => now(),
                    'metadata' => array_merge($payment->metadata ?? [], [
                        'bakong_response' => $result,
                    ]),
                ]);

                $order->update([
                    'payment_status' => 'paid',
                    'status' => 'confirmed',
                ]);

                // Add status history
                $order->statusHistories()->create([
                    'status' => 'confirmed',
                    'comment' => 'Payment confirmed via Bakong KHQR',
                    'changed_by' => $user->id,
                ]);

                return $this->success([
                    'payment_status' => 'paid',
                    'order_status' => 'confirmed',
                    'transaction_id' => $result['transaction_id'],
                ], 'Payment confirmed');
            }

            return $this->success([
                'payment_status' => 'pending',
                'order_status' => $order->status,
                'bakong_status' => $result['status'] ?? 'unknown',
            ], 'Payment pending');
        } catch (\Exception $e) {
            Log::error('Payment status check error', [
                'order' => $orderNumber,
                'error' => $e->getMessage(),
            ]);
            return $this->success([
                'payment_status' => 'pending',
                'order_status' => $order->status,
            ], 'Unable to verify payment status');
        }
    }

    /**
     * Bakong webhook callback.
     */
    public function webhook(Request $request)
    {
        $secret = config('services.bakong.webhook_secret');
        if ($secret && $request->header('X-Webhook-Secret') !== $secret) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }

        $data = $request->all();
        Log::info('Bakong webhook received', $data);

        $md5 = $data['md5'] ?? null;
        if (!$md5) {
            return response()->json(['error' => 'Missing md5'], 400);
        }

        $payment = Payment::where('payment_method', 'bakong')
            ->whereJsonContains('metadata->md5', $md5)
            ->first();

        if (!$payment) {
            Log::warning('Bakong webhook: payment not found', ['md5' => $md5]);
            return response()->json(['error' => 'Payment not found'], 404);
        }

        if ($payment->status === 'completed') {
            return response()->json(['message' => 'Already processed']);
        }

        $payment->update([
            'status' => 'completed',
            'transaction_id' => $data['hash'] ?? $data['transaction_id'] ?? null,
            'paid_at' => now(),
            'metadata' => array_merge($payment->metadata ?? [], [
                'webhook_data' => $data,
            ]),
        ]);

        $order = $payment->order;
        $order->update([
            'payment_status' => 'paid',
            'status' => 'confirmed',
        ]);

        $order->statusHistories()->create([
            'status' => 'confirmed',
            'comment' => 'Payment confirmed via Bakong webhook',
            'changed_by' => $order->user_id,
        ]);

        return response()->json(['message' => 'Payment processed successfully']);
    }

    /**
     * Manually confirm payment (used when Bakong mock mode is active).
     * The user has paid via their banking app but auto-detection is unavailable.
     */
    public function confirmPayment(Request $request, string $orderNumber)
    {
        $user = $request->user();
        $order = Order::where('order_number', $orderNumber)
            ->where('user_id', $user->id)
            ->first();

        if (!$order) {
            return $this->error('Order not found', 404);
        }

        if ($order->payment_status === 'paid') {
            return $this->success([
                'payment_status' => 'paid',
                'order_status' => $order->status,
            ], 'Payment already confirmed');
        }

        if ($order->payment_method !== 'bakong') {
            return $this->error('This order does not use Bakong payment', 400);
        }

        $payment = Payment::where('order_id', $order->id)
            ->where('payment_method', 'bakong')
            ->latest()
            ->first();

        if ($payment) {
            $payment->update([
                'status' => 'completed',
                'paid_at' => now(),
            ]);
        }

        $order->update([
            'payment_status' => 'paid',
            'status' => 'confirmed',
        ]);

        $order->statusHistories()->create([
            'status' => 'confirmed',
            'comment' => 'Payment confirmed by customer',
            'changed_by' => $user->id,
        ]);

        return $this->success([
            'payment_status' => 'paid',
            'order_status' => 'confirmed',
        ], 'Payment confirmed successfully');
    }
}
