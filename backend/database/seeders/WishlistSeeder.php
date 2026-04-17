<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Product;
use App\Models\Wishlist;
use Illuminate\Database\Seeder;

class WishlistSeeder extends Seeder
{
    public function run(): void
    {
        $dara = User::where('email', 'dara@example.com')->first();
        $sophea = User::where('email', 'sophea@example.com')->first();

        $products = Product::whereIn('slug', [
            'iphone-16-pro-max',
            'samsung-galaxy-s24-ultra',
            'google-pixel-9-pro',
            'airpods-pro-2',
            'ipad-pro-m4-13',
            'samsung-galaxy-watch-6-classic',
            'sony-wh-1000xm5',
            'nothing-phone-2a',
            'iphone-15',
            'apple-watch-ultra-2',
            'oneplus-12',
        ])->get()->keyBy('slug');

        // Sok Dara's wishlist: 6 items
        $daraWishes = [
            'samsung-galaxy-s24-ultra',
            'google-pixel-9-pro',
            'ipad-pro-m4-13',
            'sony-wh-1000xm5',
            'nothing-phone-2a',
            'iphone-15',
        ];
        foreach ($daraWishes as $slug) {
            if ($p = $products->get($slug)) {
                Wishlist::firstOrCreate([
                    'user_id' => $dara->id,
                    'product_id' => $p->id,
                ]);
            }
        }

        // Chan Sophea's wishlist: 5 items
        $sopheaWishes = [
            'iphone-16-pro-max',
            'airpods-pro-2',
            'apple-watch-ultra-2',
            'samsung-galaxy-watch-6-classic',
            'oneplus-12',
        ];
        foreach ($sopheaWishes as $slug) {
            if ($p = $products->get($slug)) {
                Wishlist::firstOrCreate([
                    'user_id' => $sophea->id,
                    'product_id' => $p->id,
                ]);
            }
        }
    }
}
