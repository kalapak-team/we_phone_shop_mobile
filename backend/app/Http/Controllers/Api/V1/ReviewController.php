<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreReviewRequest;
use App\Http\Resources\V1\ReviewResource;
use App\Http\Traits\ApiResponse;
use App\Models\Review;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    use ApiResponse;

    public function index(string $productId, Request $request)
    {
        $reviews = Review::where('product_id', $productId)
            ->approved()
            ->with('user')
            ->latest()
            ->paginate($request->input('per_page', 15));

        return $this->success(
            ReviewResource::collection($reviews),
            'Reviews retrieved successfully',
            200,
            [
                'current_page' => $reviews->currentPage(),
                'last_page' => $reviews->lastPage(),
                'per_page' => $reviews->perPage(),
                'total' => $reviews->total(),
            ]
        );
    }

    public function store(StoreReviewRequest $request)
    {
        $existing = Review::where('user_id', $request->user()->id)
            ->where('product_id', $request->product_id)
            ->first();

        if ($existing) {
            return $this->error('You have already reviewed this product', 400);
        }

        $review = Review::create([
            'user_id' => $request->user()->id,
            'product_id' => $request->product_id,
            'order_id' => $request->order_id,
            'rating' => $request->rating,
            'comment' => $request->comment,
            'is_approved' => false,
        ]);

        // Update product rating
        $this->updateProductRating($request->product_id);

        return $this->success(new ReviewResource($review->load('user')), 'Review submitted successfully', 201);
    }

    public function update(Review $review, Request $request)
    {
        if ($review->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        $request->validate([
            'rating' => ['sometimes', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:1000'],
        ]);

        $review->update($request->only(['rating', 'comment']));

        $this->updateProductRating($review->product_id);

        return $this->success(new ReviewResource($review->load('user')), 'Review updated successfully');
    }

    public function destroy(Review $review, Request $request)
    {
        if ($review->user_id !== $request->user()->id) {
            return $this->error('Unauthorized', 403);
        }

        $productId = $review->product_id;
        $review->delete();

        $this->updateProductRating($productId);

        return $this->success(null, 'Review deleted successfully');
    }

    private function updateProductRating(string $productId): void
    {
        $product = \App\Models\Product::find($productId);
        if ($product) {
            $product->update([
                'rating' => $product->reviews()->approved()->avg('rating') ?? 0,
                'review_count' => $product->reviews()->approved()->count(),
            ]);
        }
    }
}
