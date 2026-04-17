<?php

namespace Database\Seeders;

use App\Models\Banner;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Coupon;
use App\Models\Page;
use App\Models\Product;
use App\Models\ProductImage;
use App\Models\ProductVariant;
use App\Models\Setting;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class PhoneShopSeeder extends Seeder
{
    public function run(): void
    {
        $this->seedUsers();
        $this->seedBrands();
        $this->seedCategories();
        $this->seedProducts();
        $this->seedBanners();
        $this->seedCoupons();
        $this->seedSettings();
        $this->seedPages();
    }

    private function seedUsers(): void
    {
        $users = [
            [
                'full_name' => 'Super Admin',
                'email' => 'superadmin@wephoneshop.com',
                'phone' => '+85516001001',
                'password' => Hash::make('admin123'),
                'role' => 'super_admin',
            ],
            [
                'full_name' => 'Store Admin',
                'email' => 'storeadmin@wephoneshop.com',
                'phone' => '+85516001002',
                'password' => Hash::make('admin123'),
                'role' => 'admin',
            ],
            [
                'full_name' => 'Pich Borey',
                'email' => 'manager@wephoneshop.com',
                'phone' => '+85516001003',
                'password' => Hash::make('password123'),
                'role' => 'manager',
            ],
            [
                'full_name' => 'Meas Pisey',
                'email' => 'cashier@wephoneshop.com',
                'phone' => '+85516001004',
                'password' => Hash::make('password123'),
                'role' => 'cashier',
            ],
            [
                'full_name' => 'Heng Sokhom',
                'email' => 'technician@wephoneshop.com',
                'phone' => '+85516001005',
                'password' => Hash::make('password123'),
                'role' => 'technician',
            ],
            [
                'full_name' => 'Chhun Ratana',
                'email' => 'stockkeeper@wephoneshop.com',
                'phone' => '+85516001006',
                'password' => Hash::make('password123'),
                'role' => 'stock_keeper',
            ],
            [
                'full_name' => 'Ly Vibol',
                'email' => 'delivery@wephoneshop.com',
                'phone' => '+85516001007',
                'password' => Hash::make('password123'),
                'role' => 'delivery',
            ],
            [
                'full_name' => 'Noun Sreymom',
                'email' => 'accountant@wephoneshop.com',
                'phone' => '+85516001008',
                'password' => Hash::make('password123'),
                'role' => 'accountant',
            ],
            [
                'full_name' => 'Keo Chanthy',
                'email' => 'support@wephoneshop.com',
                'phone' => '+85516001009',
                'password' => Hash::make('password123'),
                'role' => 'support',
            ],
            [
                'full_name' => 'Sok Dara',
                'email' => 'customer@wephoneshop.com',
                'phone' => '+85516001010',
                'password' => Hash::make('password123'),
                'role' => 'customer',
            ],
        ];

        foreach ($users as $data) {
            User::firstOrCreate(
                ['email' => $data['email']],
                array_merge($data, [
                    'is_verified' => true,
                    'is_active' => true,
                    'email_verified_at' => now(),
                ])
            );
        }
    }

    private function seedBrands(): void
    {
        $brands = [
            ['name' => 'Apple', 'slug' => 'apple', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fa/Apple_logo_black.svg/200px-Apple_logo_black.svg.png', 'description' => 'Think Different. Premium smartphones, tablets and accessories.', 'sort_order' => 1],
            ['name' => 'Samsung', 'slug' => 'samsung', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/Samsung_Logo.svg/200px-Samsung_Logo.svg.png', 'description' => 'Galaxy ecosystem of phones, tablets and wearables.', 'sort_order' => 2],
            ['name' => 'Google', 'slug' => 'google', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2f/Google_2015_logo.svg/200px-Google_2015_logo.svg.png', 'description' => 'Pure Android experience with Pixel devices.', 'sort_order' => 3],
            ['name' => 'OnePlus', 'slug' => 'oneplus', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9e/OnePlus_logo.svg/200px-OnePlus_logo.svg.png', 'description' => 'Never Settle. Flagship killers at competitive prices.', 'sort_order' => 4],
            ['name' => 'Xiaomi', 'slug' => 'xiaomi', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ae/Xiaomi_logo_%282021-%29.svg/200px-Xiaomi_logo_%282021-%29.svg.png', 'description' => 'Innovation for everyone. Great value smartphones.', 'sort_order' => 5],
            ['name' => 'Sony', 'slug' => 'sony', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/ca/Sony_logo.svg/200px-Sony_logo.svg.png', 'description' => 'Premium audio and smartphone technology.', 'sort_order' => 6],
            ['name' => 'Nothing', 'slug' => 'nothing', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2b/Nothing_logo.svg/200px-Nothing_logo.svg.png', 'description' => 'Transparent design. Fresh approach to tech.', 'sort_order' => 7],
            ['name' => 'Huawei', 'slug' => 'huawei', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/Huawei_Logo.svg/200px-Huawei_Logo.svg.png', 'description' => 'Leading global ICT solutions provider.', 'sort_order' => 8],
            ['name' => 'Anker', 'slug' => 'anker', 'logo' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d5/Anker_logo.svg/200px-Anker_logo.svg.png', 'description' => 'Charging made smarter. Premium power accessories.', 'sort_order' => 9],
        ];

        foreach ($brands as $brand) {
            Brand::create(array_merge($brand, ['is_active' => true]));
        }
    }

    private function seedCategories(): void
    {
        $categories = [
            ['name' => 'Smartphones', 'slug' => 'smartphones', 'icon' => 'phone_android', 'image' => 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=200&h=200&fit=crop', 'description' => 'Latest smartphones from top brands', 'sort_order' => 1],
            ['name' => 'Tablets', 'slug' => 'tablets', 'icon' => 'tablet_android', 'image' => 'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=200&h=200&fit=crop', 'description' => 'Powerful tablets for work and play', 'sort_order' => 2],
            ['name' => 'Audio', 'slug' => 'audio', 'icon' => 'headphones', 'image' => 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=200&h=200&fit=crop', 'description' => 'Headphones, earbuds and speakers', 'sort_order' => 3],
            ['name' => 'Wearables', 'slug' => 'wearables', 'icon' => 'watch', 'image' => 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=200&h=200&fit=crop', 'description' => 'Smartwatches and fitness trackers', 'sort_order' => 4],
            ['name' => 'Cases & Covers', 'slug' => 'cases-covers', 'icon' => 'cases', 'image' => 'https://images.unsplash.com/photo-1601784551446-20c9e07cdbdb?w=200&h=200&fit=crop', 'description' => 'Protection for your devices', 'sort_order' => 5],
            ['name' => 'Chargers & Cables', 'slug' => 'chargers-cables', 'icon' => 'cable', 'image' => 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=200&h=200&fit=crop', 'description' => 'Fast chargers and quality cables', 'sort_order' => 6],
            ['name' => 'Screen Protectors', 'slug' => 'screen-protectors', 'icon' => 'screen_lock_portrait', 'image' => 'https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=200&h=200&fit=crop', 'description' => 'Tempered glass and film protectors', 'sort_order' => 7],
            ['name' => 'Power Banks', 'slug' => 'power-banks', 'icon' => 'battery_charging_full', 'image' => 'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=200&h=200&fit=crop', 'description' => 'Portable power on the go', 'sort_order' => 8],
        ];

        foreach ($categories as $cat) {
            Category::create(array_merge($cat, ['is_active' => true]));
        }
    }

    private function seedProducts(): void
    {
        $apple = Brand::where('slug', 'apple')->first();
        $samsung = Brand::where('slug', 'samsung')->first();
        $google = Brand::where('slug', 'google')->first();
        $oneplus = Brand::where('slug', 'oneplus')->first();
        $xiaomi = Brand::where('slug', 'xiaomi')->first();
        $sony = Brand::where('slug', 'sony')->first();
        $nothing = Brand::where('slug', 'nothing')->first();
        $anker = Brand::where('slug', 'anker')->first();

        $smartphones = Category::where('slug', 'smartphones')->first();
        $tablets = Category::where('slug', 'tablets')->first();
        $audio = Category::where('slug', 'audio')->first();
        $wearables = Category::where('slug', 'wearables')->first();
        $chargers = Category::where('slug', 'chargers-cables')->first();

        $products = [
            // ====== APPLE SMARTPHONES ======
            [
                'name' => 'iPhone 16 Pro Max',
                'slug' => 'iphone-16-pro-max',
                'short_description' => 'The most advanced iPhone ever with A18 Pro chip and 48MP camera system.',
                'description' => "iPhone 16 Pro Max features a stunning 6.9-inch Super Retina XDR display with ProMotion technology. Powered by the groundbreaking A18 Pro chip, it delivers unmatched performance for gaming, photography, and AI tasks. The pro camera system includes a 48MP main sensor, 12MP ultra-wide, and 12MP 5x telephoto lens. With up to 33 hours of video playback and USB-C with USB 3 speeds, it's the ultimate iPhone experience.",
                'brand_id' => $apple->id,
                'category_id' => $smartphones->id,
                'price' => 1199.00,
                'original_price' => 1199.00,
                'cost_price' => 900.00,
                'stock_quantity' => 50,
                'sku' => 'APL-IP16PM-256',
                'barcode' => '1940000000001',
                'weight' => 0.227,
                'is_featured' => true,
                'rating' => 4.8,
                'review_count' => 245,
                'sold_count' => 890,
                'view_count' => 15600,
                'specs' => ['display' => '6.9" Super Retina XDR OLED', 'processor' => 'A18 Pro', 'ram' => '8GB', 'storage' => '256GB', 'camera' => '48MP + 12MP + 12MP', 'battery' => '4685mAh', 'os' => 'iOS 18', 'connectivity' => '5G, Wi-Fi 7, Bluetooth 5.3'],
                'images' => [
                    'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1632661674596-df8be59a8056?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Natural Titanium', 'sku' => 'APL-IP16PM-256-NT', 'price' => 1199.00, 'stock_quantity' => 15, 'color' => 'Natural Titanium', 'storage' => '256GB'],
                    ['name' => '512GB - Natural Titanium', 'sku' => 'APL-IP16PM-512-NT', 'price' => 1399.00, 'stock_quantity' => 10, 'color' => 'Natural Titanium', 'storage' => '512GB'],
                    ['name' => '1TB - Black Titanium', 'sku' => 'APL-IP16PM-1TB-BT', 'price' => 1599.00, 'stock_quantity' => 5, 'color' => 'Black Titanium', 'storage' => '1TB'],
                ],
            ],
            [
                'name' => 'iPhone 16 Pro',
                'slug' => 'iphone-16-pro',
                'short_description' => 'Pro camera system. A18 Pro chip. Titanium design.',
                'description' => "iPhone 16 Pro features a 6.3-inch Super Retina XDR display with ProMotion and Always-On technology. The A18 Pro chip enables Apple Intelligence and delivers incredible performance. Pro camera system with 48MP Fusion camera, 48MP Ultra Wide, and 12MP 5x Telephoto.",
                'brand_id' => $apple->id,
                'category_id' => $smartphones->id,
                'price' => 999.00,
                'original_price' => 999.00,
                'cost_price' => 750.00,
                'stock_quantity' => 65,
                'sku' => 'APL-IP16P-256',
                'barcode' => '1940000000002',
                'weight' => 0.199,
                'is_featured' => true,
                'rating' => 4.7,
                'review_count' => 189,
                'sold_count' => 720,
                'view_count' => 12400,
                'specs' => ['display' => '6.3" Super Retina XDR OLED', 'processor' => 'A18 Pro', 'ram' => '8GB', 'storage' => '256GB', 'camera' => '48MP + 48MP + 12MP', 'battery' => '4323mAh', 'os' => 'iOS 18'],
                'images' => [
                    'https://images.unsplash.com/photo-1591337676887-a217a6970a8a?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1565849904461-04a58ad377e0?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Desert Titanium', 'sku' => 'APL-IP16P-256-DT', 'price' => 999.00, 'stock_quantity' => 20, 'color' => 'Desert Titanium', 'storage' => '256GB'],
                    ['name' => '512GB - Black Titanium', 'sku' => 'APL-IP16P-512-BT', 'price' => 1199.00, 'stock_quantity' => 15, 'color' => 'Black Titanium', 'storage' => '512GB'],
                ],
            ],
            [
                'name' => 'iPhone 16',
                'slug' => 'iphone-16',
                'short_description' => 'A new era of iPhone with A18 chip and vibrant colors.',
                'description' => "iPhone 16 brings Apple Intelligence to everyone with the powerful A18 chip. Featuring a 48MP camera with 2x Telephoto, stunning color options, and all-day battery life. The Camera Control button gives you a new way to capture your world.",
                'brand_id' => $apple->id,
                'category_id' => $smartphones->id,
                'price' => 799.00,
                'original_price' => 799.00,
                'cost_price' => 580.00,
                'stock_quantity' => 80,
                'sku' => 'APL-IP16-128',
                'barcode' => '1940000000003',
                'weight' => 0.170,
                'is_featured' => false,
                'rating' => 4.6,
                'review_count' => 312,
                'sold_count' => 1150,
                'view_count' => 18900,
                'specs' => ['display' => '6.1" Super Retina XDR OLED', 'processor' => 'A18', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '48MP + 12MP', 'battery' => '3561mAh', 'os' => 'iOS 18'],
                'images' => [
                    'https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1592286927505-1def25115558?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Ultramarine', 'sku' => 'APL-IP16-128-UM', 'price' => 799.00, 'stock_quantity' => 25, 'color' => 'Ultramarine', 'storage' => '128GB'],
                    ['name' => '256GB - Pink', 'sku' => 'APL-IP16-256-PK', 'price' => 899.00, 'stock_quantity' => 20, 'color' => 'Pink', 'storage' => '256GB'],
                ],
            ],
            [
                'name' => 'iPhone 15',
                'slug' => 'iphone-15',
                'short_description' => 'Dynamic Island. 48MP camera. USB-C. Still incredible.',
                'description' => "iPhone 15 features the Dynamic Island, a powerful 48MP camera system, and USB-C connectivity. With the A16 Bionic chip and aluminum design, it's the smart choice for those who want premium without the Pro price.",
                'brand_id' => $apple->id,
                'category_id' => $smartphones->id,
                'price' => 599.00,
                'original_price' => 699.00,
                'cost_price' => 450.00,
                'stock_quantity' => 100,
                'sku' => 'APL-IP15-128',
                'barcode' => '1940000000004',
                'weight' => 0.171,
                'is_featured' => false,
                'rating' => 4.5,
                'review_count' => 578,
                'sold_count' => 2340,
                'view_count' => 28000,
                'specs' => ['display' => '6.1" Super Retina XDR OLED', 'processor' => 'A16 Bionic', 'ram' => '6GB', 'storage' => '128GB', 'camera' => '48MP + 12MP', 'battery' => '3349mAh', 'os' => 'iOS 17'],
                'images' => [
                    'https://images.unsplash.com/photo-1696446702183-cbd13d78e1e7?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Blue', 'sku' => 'APL-IP15-128-BL', 'price' => 599.00, 'stock_quantity' => 30, 'color' => 'Blue', 'storage' => '128GB'],
                    ['name' => '256GB - Black', 'sku' => 'APL-IP15-256-BK', 'price' => 699.00, 'stock_quantity' => 25, 'color' => 'Black', 'storage' => '256GB'],
                ],
            ],

            // ====== SAMSUNG SMARTPHONES ======
            [
                'name' => 'Samsung Galaxy S24 Ultra',
                'slug' => 'samsung-galaxy-s24-ultra',
                'short_description' => 'The ultimate Galaxy with built-in S Pen and Galaxy AI.',
                'description' => "Galaxy S24 Ultra is the pinnacle of Samsung engineering with a 6.8-inch QHD+ Dynamic AMOLED 2X display, Snapdragon 8 Gen 3 processor, and Galaxy AI features. The 200MP camera system captures incredible detail, while the built-in S Pen and titanium frame make it the ultimate productivity tool.",
                'brand_id' => $samsung->id,
                'category_id' => $smartphones->id,
                'price' => 1299.00,
                'original_price' => 1299.00,
                'cost_price' => 950.00,
                'stock_quantity' => 40,
                'sku' => 'SAM-S24U-256',
                'barcode' => '1940000000005',
                'weight' => 0.232,
                'is_featured' => true,
                'rating' => 4.7,
                'review_count' => 367,
                'sold_count' => 650,
                'view_count' => 14200,
                'specs' => ['display' => '6.8" QHD+ Dynamic AMOLED 2X', 'processor' => 'Snapdragon 8 Gen 3', 'ram' => '12GB', 'storage' => '256GB', 'camera' => '200MP + 50MP + 12MP + 10MP', 'battery' => '5000mAh', 'os' => 'Android 14, One UI 6.1'],
                'images' => [
                    'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1678685888221-cda773a3dcdb?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Titanium Gray', 'sku' => 'SAM-S24U-256-TG', 'price' => 1299.00, 'stock_quantity' => 12, 'color' => 'Titanium Gray', 'storage' => '256GB'],
                    ['name' => '512GB - Titanium Violet', 'sku' => 'SAM-S24U-512-TV', 'price' => 1419.00, 'stock_quantity' => 8, 'color' => 'Titanium Violet', 'storage' => '512GB'],
                    ['name' => '1TB - Titanium Black', 'sku' => 'SAM-S24U-1TB-TB', 'price' => 1659.00, 'stock_quantity' => 5, 'color' => 'Titanium Black', 'storage' => '1TB'],
                ],
            ],
            [
                'name' => 'Samsung Galaxy S24',
                'slug' => 'samsung-galaxy-s24',
                'short_description' => 'Galaxy AI at your fingertips. Premium compact flagship.',
                'description' => "Galaxy S24 packs flagship features into a compact 6.2-inch frame. With Snapdragon 8 Gen 3, 50MP camera, and Galaxy AI features like Live Translate and Circle to Search, it's incredibly capable.",
                'brand_id' => $samsung->id,
                'category_id' => $smartphones->id,
                'price' => 799.00,
                'original_price' => 799.00,
                'cost_price' => 560.00,
                'stock_quantity' => 70,
                'sku' => 'SAM-S24-128',
                'barcode' => '1940000000006',
                'weight' => 0.167,
                'is_featured' => false,
                'rating' => 4.5,
                'review_count' => 234,
                'sold_count' => 980,
                'view_count' => 11800,
                'specs' => ['display' => '6.2" FHD+ Dynamic AMOLED 2X', 'processor' => 'Snapdragon 8 Gen 3', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '50MP + 12MP + 10MP', 'battery' => '4000mAh', 'os' => 'Android 14, One UI 6.1'],
                'images' => [
                    'https://images.unsplash.com/photo-1610945264803-c22b62d2a7b3?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Onyx Black', 'sku' => 'SAM-S24-128-OB', 'price' => 799.00, 'stock_quantity' => 25, 'color' => 'Onyx Black', 'storage' => '128GB'],
                    ['name' => '256GB - Cobalt Violet', 'sku' => 'SAM-S24-256-CV', 'price' => 859.00, 'stock_quantity' => 20, 'color' => 'Cobalt Violet', 'storage' => '256GB'],
                ],
            ],
            [
                'name' => 'Samsung Galaxy Z Fold 6',
                'slug' => 'samsung-galaxy-z-fold-6',
                'short_description' => 'The foldable that does it all. Unfold your world.',
                'description' => "Galaxy Z Fold 6 redefines what a smartphone can be. Unfold to a 7.6-inch tablet-sized display for multitasking, then fold it into a pocket-friendly 6.3-inch device. With Snapdragon 8 Gen 3 and Galaxy AI, it's the most versatile device ever.",
                'brand_id' => $samsung->id,
                'category_id' => $smartphones->id,
                'price' => 1899.00,
                'original_price' => 1899.00,
                'cost_price' => 1350.00,
                'stock_quantity' => 25,
                'sku' => 'SAM-ZF6-256',
                'barcode' => '1940000000007',
                'weight' => 0.239,
                'is_featured' => true,
                'rating' => 4.4,
                'review_count' => 128,
                'sold_count' => 280,
                'view_count' => 9800,
                'specs' => ['display' => '7.6" QXGA+ Dynamic AMOLED 2X (Inner), 6.3" HD+ (Cover)', 'processor' => 'Snapdragon 8 Gen 3', 'ram' => '12GB', 'storage' => '256GB', 'camera' => '50MP + 12MP + 10MP', 'battery' => '4400mAh', 'os' => 'Android 14, One UI 6.1.1'],
                'images' => [
                    'https://images.unsplash.com/photo-1628744448840-55bdb2497bd4?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Navy', 'sku' => 'SAM-ZF6-256-NV', 'price' => 1899.00, 'stock_quantity' => 10, 'color' => 'Navy', 'storage' => '256GB'],
                    ['name' => '512GB - Silver Shadow', 'sku' => 'SAM-ZF6-512-SS', 'price' => 2019.00, 'stock_quantity' => 8, 'color' => 'Silver Shadow', 'storage' => '512GB'],
                ],
            ],
            [
                'name' => 'Samsung Galaxy A55',
                'slug' => 'samsung-galaxy-a55',
                'short_description' => 'Awesome experience at an awesome price.',
                'description' => "Galaxy A55 5G delivers a premium experience without the premium price. Features a stunning 6.6-inch Super AMOLED display, powerful Exynos 1480 chip, and versatile triple camera system.",
                'brand_id' => $samsung->id,
                'category_id' => $smartphones->id,
                'price' => 329.00,
                'original_price' => 429.00,
                'cost_price' => 220.00,
                'stock_quantity' => 120,
                'sku' => 'SAM-A55-128',
                'barcode' => '1940000000008',
                'weight' => 0.213,
                'is_featured' => false,
                'rating' => 4.3,
                'review_count' => 456,
                'sold_count' => 1800,
                'view_count' => 22000,
                'specs' => ['display' => '6.6" FHD+ Super AMOLED', 'processor' => 'Exynos 1480', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '50MP + 12MP + 5MP', 'battery' => '5000mAh', 'os' => 'Android 14, One UI 6.1'],
                'images' => [
                    'https://images.unsplash.com/photo-1598327105666-5b89351aff97?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Awesome Navy', 'sku' => 'SAM-A55-128-AN', 'price' => 329.00, 'stock_quantity' => 40, 'color' => 'Awesome Navy', 'storage' => '128GB'],
                    ['name' => '256GB - Awesome Lilac', 'sku' => 'SAM-A55-256-AL', 'price' => 389.00, 'stock_quantity' => 30, 'color' => 'Awesome Lilac', 'storage' => '256GB'],
                ],
            ],

            // ====== GOOGLE SMARTPHONES ======
            [
                'name' => 'Google Pixel 9 Pro',
                'slug' => 'google-pixel-9-pro',
                'short_description' => 'The best of Google AI in a beautifully crafted phone.',
                'description' => "Pixel 9 Pro features Google's most advanced AI capabilities with Tensor G4 chip. The 50MP triple camera system with 30x Super Res Zoom captures stunning photos in any light. 7 years of OS and security updates.",
                'brand_id' => $google->id,
                'category_id' => $smartphones->id,
                'price' => 999.00,
                'original_price' => 999.00,
                'cost_price' => 720.00,
                'stock_quantity' => 45,
                'sku' => 'GOO-PX9P-128',
                'barcode' => '1940000000009',
                'weight' => 0.199,
                'is_featured' => true,
                'rating' => 4.6,
                'review_count' => 167,
                'sold_count' => 420,
                'view_count' => 8900,
                'specs' => ['display' => '6.3" LTPO OLED, 120Hz', 'processor' => 'Google Tensor G4', 'ram' => '16GB', 'storage' => '128GB', 'camera' => '50MP + 48MP + 48MP', 'battery' => '4700mAh', 'os' => 'Android 15'],
                'images' => [
                    'https://images.unsplash.com/photo-1598327105666-5b89351aff97?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1605236453806-6ff36851218e?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Porcelain', 'sku' => 'GOO-PX9P-128-PC', 'price' => 999.00, 'stock_quantity' => 15, 'color' => 'Porcelain', 'storage' => '128GB'],
                    ['name' => '256GB - Hazel', 'sku' => 'GOO-PX9P-256-HZ', 'price' => 1059.00, 'stock_quantity' => 12, 'color' => 'Hazel', 'storage' => '256GB'],
                ],
            ],
            [
                'name' => 'Google Pixel 9',
                'slug' => 'google-pixel-9',
                'short_description' => 'AI-powered. Beautifully designed. Remarkably capable.',
                'description' => "Pixel 9 makes Google AI accessible to everyone. With a 50MP camera, Tensor G4, and a beautiful satin finish, it delivers exceptional value with 7 years of guaranteed updates.",
                'brand_id' => $google->id,
                'category_id' => $smartphones->id,
                'price' => 799.00,
                'original_price' => 799.00,
                'cost_price' => 560.00,
                'stock_quantity' => 55,
                'sku' => 'GOO-PX9-128',
                'barcode' => '1940000000010',
                'weight' => 0.198,
                'is_featured' => false,
                'rating' => 4.5,
                'review_count' => 203,
                'sold_count' => 580,
                'view_count' => 7600,
                'specs' => ['display' => '6.3" OLED, 120Hz', 'processor' => 'Google Tensor G4', 'ram' => '12GB', 'storage' => '128GB', 'camera' => '50MP + 48MP', 'battery' => '4700mAh', 'os' => 'Android 15'],
                'images' => [
                    'https://images.unsplash.com/photo-1605236453806-6ff36851218e?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Obsidian', 'sku' => 'GOO-PX9-128-OB', 'price' => 799.00, 'stock_quantity' => 20, 'color' => 'Obsidian', 'storage' => '128GB'],
                ],
            ],

            // ====== ONEPLUS ======
            [
                'name' => 'OnePlus 12',
                'slug' => 'oneplus-12',
                'short_description' => 'Never Settle. Hasselblad camera. Snapdragon 8 Gen 3.',
                'description' => "OnePlus 12 is the ultimate flagship with Snapdragon 8 Gen 3, Hasselblad-tuned 50MP triple camera, 100W SUPERVOOC charging, and a gorgeous 2K 120Hz ProXDR display.",
                'brand_id' => $oneplus->id,
                'category_id' => $smartphones->id,
                'price' => 799.00,
                'original_price' => 899.00,
                'cost_price' => 550.00,
                'stock_quantity' => 35,
                'sku' => 'OP-12-256',
                'barcode' => '1940000000011',
                'weight' => 0.220,
                'is_featured' => true,
                'rating' => 4.5,
                'review_count' => 178,
                'sold_count' => 560,
                'view_count' => 9200,
                'specs' => ['display' => '6.82" 2K LTPO AMOLED, 120Hz', 'processor' => 'Snapdragon 8 Gen 3', 'ram' => '12GB', 'storage' => '256GB', 'camera' => '50MP + 48MP + 64MP', 'battery' => '5400mAh', 'os' => 'Android 14, OxygenOS 14', 'charging' => '100W SUPERVOOC'],
                'images' => [
                    'https://images.unsplash.com/photo-1546054454-aa26e2b734c7?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Silky Black', 'sku' => 'OP-12-256-SB', 'price' => 799.00, 'stock_quantity' => 15, 'color' => 'Silky Black', 'storage' => '256GB'],
                    ['name' => '512GB - Flowy Emerald', 'sku' => 'OP-12-512-FE', 'price' => 899.00, 'stock_quantity' => 10, 'color' => 'Flowy Emerald', 'storage' => '512GB'],
                ],
            ],

            // ====== XIAOMI ======
            [
                'name' => 'Xiaomi 14 Ultra',
                'slug' => 'xiaomi-14-ultra',
                'short_description' => 'Leica optics. 1-inch sensor. Photography redefined.',
                'description' => "Xiaomi 14 Ultra co-engineered with Leica features a stunning 1-inch main sensor and Leica Summilux lens system. The Snapdragon 8 Gen 3, 120W HyperCharge, and IP68 rating make it a true flagship.",
                'brand_id' => $xiaomi->id,
                'category_id' => $smartphones->id,
                'price' => 899.00,
                'original_price' => 999.00,
                'cost_price' => 620.00,
                'stock_quantity' => 30,
                'sku' => 'XM-14U-256',
                'barcode' => '1940000000012',
                'weight' => 0.224,
                'is_featured' => true,
                'rating' => 4.6,
                'review_count' => 134,
                'sold_count' => 380,
                'view_count' => 7800,
                'specs' => ['display' => '6.73" 2K LTPO AMOLED, 120Hz', 'processor' => 'Snapdragon 8 Gen 3', 'ram' => '16GB', 'storage' => '256GB', 'camera' => '50MP Leica 1" + 50MP + 50MP + 50MP', 'battery' => '5300mAh', 'os' => 'Android 14, HyperOS', 'charging' => '120W HyperCharge'],
                'images' => [
                    'https://images.unsplash.com/photo-1574944985070-8f3ebc6b79d2?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Black', 'sku' => 'XM-14U-256-BK', 'price' => 899.00, 'stock_quantity' => 12, 'color' => 'Black', 'storage' => '256GB'],
                    ['name' => '512GB - White', 'sku' => 'XM-14U-512-WH', 'price' => 999.00, 'stock_quantity' => 8, 'color' => 'White', 'storage' => '512GB'],
                ],
            ],
            [
                'name' => 'Xiaomi Redmi Note 13 Pro',
                'slug' => 'xiaomi-redmi-note-13-pro',
                'short_description' => 'Amazing camera. Amazing price. The value champion.',
                'description' => "Redmi Note 13 Pro delivers an incredible 200MP camera, 120Hz AMOLED display, and 67W turbo charging at an unbeatable price. It's the best value mid-range phone on the market.",
                'brand_id' => $xiaomi->id,
                'category_id' => $smartphones->id,
                'price' => 279.00,
                'original_price' => 349.00,
                'cost_price' => 180.00,
                'stock_quantity' => 150,
                'sku' => 'XM-RN13P-128',
                'barcode' => '1940000000013',
                'weight' => 0.187,
                'is_featured' => false,
                'rating' => 4.4,
                'review_count' => 623,
                'sold_count' => 3200,
                'view_count' => 35000,
                'specs' => ['display' => '6.67" FHD+ AMOLED, 120Hz', 'processor' => 'Snapdragon 7s Gen 2', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '200MP + 8MP + 2MP', 'battery' => '5100mAh', 'os' => 'Android 13, MIUI 14', 'charging' => '67W Turbo Charge'],
                'images' => [
                    'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Midnight Black', 'sku' => 'XM-RN13P-128-MB', 'price' => 279.00, 'stock_quantity' => 50, 'color' => 'Midnight Black', 'storage' => '128GB'],
                    ['name' => '256GB - Aurora Purple', 'sku' => 'XM-RN13P-256-AP', 'price' => 319.00, 'stock_quantity' => 40, 'color' => 'Aurora Purple', 'storage' => '256GB'],
                ],
            ],

            // ====== NOTHING ======
            [
                'name' => 'Nothing Phone (2a)',
                'slug' => 'nothing-phone-2a',
                'short_description' => 'The transparent icon. Glyph Interface. Pure design.',
                'description' => "Nothing Phone (2a) features the iconic transparent design with Glyph Interface LED system. The Dimensity 7200 Pro, 50MP camera, and clean Nothing OS deliver a unique and delightful experience.",
                'brand_id' => $nothing->id,
                'category_id' => $smartphones->id,
                'price' => 349.00,
                'original_price' => 349.00,
                'cost_price' => 230.00,
                'stock_quantity' => 40,
                'sku' => 'NTH-PH2A-128',
                'barcode' => '1940000000014',
                'weight' => 0.190,
                'is_featured' => false,
                'rating' => 4.3,
                'review_count' => 245,
                'sold_count' => 890,
                'view_count' => 12500,
                'specs' => ['display' => '6.7" FHD+ AMOLED, 120Hz', 'processor' => 'Dimensity 7200 Pro', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '50MP + 50MP', 'battery' => '5000mAh', 'os' => 'Android 14, Nothing OS 2.5'],
                'images' => [
                    'https://images.unsplash.com/photo-1585060544812-6b45742d762f?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Black', 'sku' => 'NTH-PH2A-128-BK', 'price' => 349.00, 'stock_quantity' => 15, 'color' => 'Black', 'storage' => '128GB'],
                    ['name' => '256GB - White', 'sku' => 'NTH-PH2A-256-WH', 'price' => 399.00, 'stock_quantity' => 10, 'color' => 'White', 'storage' => '256GB'],
                ],
            ],

            // ====== TABLETS ======
            [
                'name' => 'iPad Pro M4 13"',
                'slug' => 'ipad-pro-m4-13',
                'short_description' => 'The thinnest, most powerful iPad ever. M4 chip inside.',
                'description' => "iPad Pro with M4 is the ultimate creative and productivity tool. The stunning Ultra Retina XDR display, M4 chip, and Thunderbolt connectivity make it more powerful than most laptops.",
                'brand_id' => $apple->id,
                'category_id' => $tablets->id,
                'price' => 1299.00,
                'original_price' => 1299.00,
                'cost_price' => 950.00,
                'stock_quantity' => 30,
                'sku' => 'APL-IPADP-M4-256',
                'barcode' => '1940000000015',
                'weight' => 0.579,
                'is_featured' => true,
                'rating' => 4.9,
                'review_count' => 156,
                'sold_count' => 340,
                'view_count' => 11000,
                'specs' => ['display' => '13" Ultra Retina XDR OLED', 'processor' => 'Apple M4', 'ram' => '16GB', 'storage' => '256GB', 'camera' => '12MP Wide', 'battery' => '10 hours', 'os' => 'iPadOS 18'],
                'images' => [
                    'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=400&h=400&fit=crop',
                    'https://images.unsplash.com/photo-1585790050230-5dd28404ccb9?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '256GB - Space Black', 'sku' => 'APL-IPADP-M4-256-SB', 'price' => 1299.00, 'stock_quantity' => 12, 'color' => 'Space Black', 'storage' => '256GB'],
                    ['name' => '512GB - Silver', 'sku' => 'APL-IPADP-M4-512-SL', 'price' => 1499.00, 'stock_quantity' => 8, 'color' => 'Silver', 'storage' => '512GB'],
                ],
            ],
            [
                'name' => 'Samsung Galaxy Tab S9',
                'slug' => 'samsung-galaxy-tab-s9',
                'short_description' => 'The ultimate Android tablet with S Pen included.',
                'description' => "Galaxy Tab S9 delivers a premium tablet experience with an 11-inch Dynamic AMOLED 2X display, Snapdragon 8 Gen 2, and S Pen included. Water-resistant IP68 design.",
                'brand_id' => $samsung->id,
                'category_id' => $tablets->id,
                'price' => 799.00,
                'original_price' => 849.00,
                'cost_price' => 560.00,
                'stock_quantity' => 35,
                'sku' => 'SAM-TABS9-128',
                'barcode' => '1940000000016',
                'weight' => 0.498,
                'is_featured' => false,
                'rating' => 4.5,
                'review_count' => 189,
                'sold_count' => 420,
                'view_count' => 8500,
                'specs' => ['display' => '11" Dynamic AMOLED 2X, 120Hz', 'processor' => 'Snapdragon 8 Gen 2', 'ram' => '8GB', 'storage' => '128GB', 'camera' => '13MP + 8MP', 'battery' => '8400mAh', 'os' => 'Android 14, One UI 6'],
                'images' => [
                    'https://images.unsplash.com/photo-1561154464-82e9aab32f4d?w=400&h=400&fit=crop',
                ],
                'variants' => [
                    ['name' => '128GB - Graphite', 'sku' => 'SAM-TABS9-128-GR', 'price' => 799.00, 'stock_quantity' => 15, 'color' => 'Graphite', 'storage' => '128GB'],
                ],
            ],

            // ====== AUDIO ======
            [
                'name' => 'AirPods Pro 2',
                'slug' => 'airpods-pro-2',
                'short_description' => 'Intelligent noise cancellation. Immersive sound. Magical.',
                'description' => "AirPods Pro 2 with USB-C deliver up to 2x more Active Noise Cancellation, Adaptive Audio, and Personalized Spatial Audio. With a MagSafe charging case and IP54 water resistance.",
                'brand_id' => $apple->id,
                'category_id' => $audio->id,
                'price' => 249.00,
                'original_price' => 249.00,
                'cost_price' => 170.00,
                'stock_quantity' => 100,
                'sku' => 'APL-APP2-USB',
                'barcode' => '1940000000017',
                'weight' => 0.050,
                'is_featured' => true,
                'rating' => 4.7,
                'review_count' => 890,
                'sold_count' => 4500,
                'view_count' => 45000,
                'specs' => ['type' => 'True Wireless', 'driver' => 'Apple H2 Chip', 'anc' => 'Active Noise Cancellation', 'battery' => '6h (30h with case)', 'connectivity' => 'Bluetooth 5.3', 'water_resistance' => 'IP54'],
                'images' => [
                    'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],
            [
                'name' => 'Sony WH-1000XM5',
                'slug' => 'sony-wh-1000xm5',
                'short_description' => 'Industry-leading noise cancellation. Exceptional sound.',
                'description' => "Sony WH-1000XM5 headphones deliver industry-leading noise cancellation with two processors and eight microphones. 30-hour battery life, multipoint connection, and crystal-clear calls.",
                'brand_id' => $sony->id,
                'category_id' => $audio->id,
                'price' => 299.00,
                'original_price' => 399.00,
                'cost_price' => 200.00,
                'stock_quantity' => 60,
                'sku' => 'SNY-XM5-BK',
                'barcode' => '1940000000018',
                'weight' => 0.250,
                'is_featured' => false,
                'rating' => 4.8,
                'review_count' => 567,
                'sold_count' => 2100,
                'view_count' => 19000,
                'specs' => ['type' => 'Over-Ear Wireless', 'driver' => '30mm', 'anc' => 'Dual Processor Noise Cancellation', 'battery' => '30 hours', 'connectivity' => 'Bluetooth 5.2, 3.5mm', 'weight' => '250g'],
                'images' => [
                    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],
            [
                'name' => 'Samsung Galaxy Buds3 Pro',
                'slug' => 'samsung-galaxy-buds3-pro',
                'short_description' => 'Blade lights design. Ultra Hi-Fi sound. AI noise control.',
                'description' => "Galaxy Buds3 Pro feature a striking blade lights design, dual amplifier for Ultra Hi-Fi sound, and AI-powered noise control. 360 Audio with head tracking for immersive sound.",
                'brand_id' => $samsung->id,
                'category_id' => $audio->id,
                'price' => 249.00,
                'original_price' => 249.00,
                'cost_price' => 160.00,
                'stock_quantity' => 75,
                'sku' => 'SAM-GB3P-SL',
                'barcode' => '1940000000019',
                'weight' => 0.048,
                'is_featured' => false,
                'rating' => 4.4,
                'review_count' => 234,
                'sold_count' => 980,
                'view_count' => 8900,
                'specs' => ['type' => 'True Wireless', 'driver' => '10.5mm + 6.1mm Planar', 'anc' => 'Intelligent ANC', 'battery' => '7h (30h with case)', 'connectivity' => 'Bluetooth 5.4', 'water_resistance' => 'IP57'],
                'images' => [
                    'https://images.unsplash.com/photo-1590658268037-6bf12f032f55?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],

            // ====== WEARABLES ======
            [
                'name' => 'Apple Watch Ultra 2',
                'slug' => 'apple-watch-ultra-2',
                'short_description' => 'The most rugged and capable Apple Watch.',
                'description' => "Apple Watch Ultra 2 is built for exploration and endurance. With a 49mm titanium case, the brightest Apple display ever, precision dual-frequency GPS, and up to 36 hours of battery life.",
                'brand_id' => $apple->id,
                'category_id' => $wearables->id,
                'price' => 799.00,
                'original_price' => 799.00,
                'cost_price' => 550.00,
                'stock_quantity' => 25,
                'sku' => 'APL-AWU2-49',
                'barcode' => '1940000000020',
                'weight' => 0.061,
                'is_featured' => true,
                'rating' => 4.8,
                'review_count' => 345,
                'sold_count' => 1200,
                'view_count' => 15000,
                'specs' => ['display' => '49mm Always-On Retina LTPO2 OLED', 'processor' => 'Apple S9 SiP', 'battery' => '36 hours', 'water_resistance' => '100m / EN13319', 'connectivity' => 'GPS + Cellular, Wi-Fi, BT 5.3', 'material' => 'Titanium'],
                'images' => [
                    'https://images.unsplash.com/photo-1546868871-af0de0ae72be?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],
            [
                'name' => 'Samsung Galaxy Watch 6 Classic',
                'slug' => 'samsung-galaxy-watch-6-classic',
                'short_description' => 'Classic design meets cutting-edge health tracking.',
                'description' => "Galaxy Watch 6 Classic brings back the iconic rotating bezel with advanced health monitoring including BIA body composition, sleep coaching, and heart rhythm monitoring.",
                'brand_id' => $samsung->id,
                'category_id' => $wearables->id,
                'price' => 399.00,
                'original_price' => 429.00,
                'cost_price' => 260.00,
                'stock_quantity' => 40,
                'sku' => 'SAM-GW6C-47',
                'barcode' => '1940000000021',
                'weight' => 0.059,
                'is_featured' => false,
                'rating' => 4.5,
                'review_count' => 278,
                'sold_count' => 890,
                'view_count' => 9500,
                'specs' => ['display' => '47mm 1.47" Super AMOLED', 'processor' => 'Exynos W930', 'battery' => '40 hours', 'water_resistance' => '5ATM + IP68', 'connectivity' => 'GPS, Wi-Fi, BT 5.3', 'material' => 'Stainless Steel'],
                'images' => [
                    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],

            // ====== CHARGERS ======
            [
                'name' => 'Anker 737 GaN 120W Charger',
                'slug' => 'anker-737-gan-120w-charger',
                'short_description' => 'Charge 3 devices at once. GaN II technology.',
                'description' => "Anker 737 GaNPrime 120W charger features PowerIQ 4.0 technology to intelligently distribute power across 3 ports. Compact GaN II design charges a MacBook Pro and iPhone simultaneously.",
                'brand_id' => $anker->id,
                'category_id' => $chargers->id,
                'price' => 74.99,
                'original_price' => 94.99,
                'cost_price' => 45.00,
                'stock_quantity' => 200,
                'sku' => 'ANK-737-120W',
                'barcode' => '1940000000022',
                'weight' => 0.187,
                'is_featured' => false,
                'rating' => 4.6,
                'review_count' => 456,
                'sold_count' => 3200,
                'view_count' => 18000,
                'specs' => ['output' => '120W Total', 'ports' => '2x USB-C, 1x USB-A', 'technology' => 'GaN II, PowerIQ 4.0', 'input' => '100-240V', 'weight' => '187g'],
                'images' => [
                    'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],
            [
                'name' => 'Apple MagSafe Charger',
                'slug' => 'apple-magsafe-charger',
                'short_description' => 'Perfectly aligned. Effortlessly wireless.',
                'description' => "The MagSafe Charger delivers a perfectly aligned charging experience for iPhone and AirPods. Magnets snap to the back of your iPhone for faster wireless charging up to 15W.",
                'brand_id' => $apple->id,
                'category_id' => $chargers->id,
                'price' => 39.00,
                'original_price' => 39.00,
                'cost_price' => 22.00,
                'stock_quantity' => 150,
                'sku' => 'APL-MAGSAFE-1M',
                'barcode' => '1940000000023',
                'weight' => 0.040,
                'is_featured' => false,
                'rating' => 4.4,
                'review_count' => 789,
                'sold_count' => 5600,
                'view_count' => 25000,
                'specs' => ['output' => '15W', 'type' => 'Wireless MagSafe', 'cable_length' => '1m', 'compatibility' => 'iPhone 12 and later, AirPods'],
                'images' => [
                    'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=400&h=400&fit=crop',
                ],
                'variants' => [],
            ],
        ];

        foreach ($products as $data) {
            $images = $data['images'] ?? [];
            $variants = $data['variants'] ?? [];
            unset($data['images'], $data['variants']);

            $data['is_active'] = true;

            $product = Product::create($data);

            // Create product images
            foreach ($images as $i => $url) {
                ProductImage::create([
                    'product_id' => $product->id,
                    'image_url' => $url,
                    'sort_order' => $i,
                    'is_primary' => $i === 0,
                ]);
            }

            // Create variants
            foreach ($variants as $variant) {
                ProductVariant::create(array_merge($variant, [
                    'product_id' => $product->id,
                ]));
            }
        }
    }

    private function seedBanners(): void
    {
        $banners = [
            [
                'title' => 'iPhone 16 Pro Max',
                'subtitle' => 'The most advanced iPhone. Starting at $1,199.',
                'image' => 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=1200&h=500&fit=crop',
                'link' => '/products/iphone-16-pro-max',
                'sort_order' => 1,
                'starts_at' => now()->subMonth(),
                'ends_at' => now()->addMonths(6),
            ],
            [
                'title' => 'Galaxy S24 Ultra',
                'subtitle' => 'Galaxy AI is here. Experience the future.',
                'image' => 'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?w=1200&h=500&fit=crop',
                'link' => '/products/samsung-galaxy-s24-ultra',
                'sort_order' => 2,
                'starts_at' => now()->subMonth(),
                'ends_at' => now()->addMonths(6),
            ],
            [
                'title' => 'Summer Sale',
                'subtitle' => 'Up to 30% off on selected accessories.',
                'image' => 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=1200&h=500&fit=crop',
                'link' => '/products?sale=1',
                'sort_order' => 3,
                'starts_at' => now()->subWeek(),
                'ends_at' => now()->addMonths(2),
            ],
            [
                'title' => 'AirPods Pro 2',
                'subtitle' => 'Immersive sound. Intelligent noise cancellation.',
                'image' => 'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=1200&h=500&fit=crop',
                'link' => '/products/airpods-pro-2',
                'sort_order' => 4,
                'starts_at' => now()->subMonth(),
                'ends_at' => now()->addMonths(6),
            ],
            [
                'title' => 'Trade-In Program',
                'subtitle' => 'Get up to $800 credit for your old device.',
                'image' => 'https://images.unsplash.com/photo-1556656793-08538906a9f8?w=1200&h=500&fit=crop',
                'link' => '/pages/trade-in',
                'sort_order' => 5,
                'starts_at' => now()->subMonth(),
                'ends_at' => now()->addYear(),
            ],
        ];

        foreach ($banners as $banner) {
            Banner::create(array_merge($banner, ['is_active' => true]));
        }
    }

    private function seedCoupons(): void
    {
        Coupon::create([
            'code' => 'WELCOME10',
            'description' => '10% off your first order',
            'type' => 'percentage',
            'value' => 10.00,
            'min_order' => 50.00,
            'max_discount' => 100.00,
            'usage_limit' => 1000,
            'starts_at' => now()->subMonth(),
            'ends_at' => now()->addYear(),
            'is_active' => true,
        ]);

        Coupon::create([
            'code' => 'SAVE20',
            'description' => '$20 off orders over $200',
            'type' => 'fixed',
            'value' => 20.00,
            'min_order' => 200.00,
            'usage_limit' => 500,
            'starts_at' => now()->subMonth(),
            'ends_at' => now()->addMonths(6),
            'is_active' => true,
        ]);

        Coupon::create([
            'code' => 'SUMMER25',
            'description' => '25% off, max $50 discount',
            'type' => 'percentage',
            'value' => 25.00,
            'min_order' => 100.00,
            'max_discount' => 50.00,
            'usage_limit' => 200,
            'starts_at' => now(),
            'ends_at' => now()->addMonths(3),
            'is_active' => true,
        ]);
    }

    private function seedSettings(): void
    {
        $settings = [
            ['key' => 'store_name', 'value' => 'We Phone Shop', 'group' => 'general'],
            ['key' => 'store_email', 'value' => 'info@wephoneshop.com', 'group' => 'general'],
            ['key' => 'store_phone', 'value' => '+855 12 345 678', 'group' => 'general'],
            ['key' => 'store_address', 'value' => '#123 Street 271, Phnom Penh, Cambodia', 'group' => 'general'],
            ['key' => 'currency', 'value' => 'USD', 'group' => 'general'],
            ['key' => 'shipping_fee', 'value' => '5.00', 'group' => 'shipping'],
            ['key' => 'free_shipping_threshold', 'value' => '100.00', 'group' => 'shipping'],
            ['key' => 'tax_rate', 'value' => '0', 'group' => 'tax'],
            ['key' => 'about_us', 'value' => 'We Phone Shop is Cambodia\'s premier destination for smartphones, tablets, and accessories. We offer genuine products from the world\'s top brands at competitive prices with excellent customer service.', 'group' => 'general'],
        ];

        foreach ($settings as $setting) {
            Setting::create($setting);
        }
    }

    private function seedPages(): void
    {
        Page::create([
            'title' => 'About Us',
            'slug' => 'about-us',
            'content' => '<h2>Welcome to We Phone Shop</h2><p>We Phone Shop is Cambodia\'s leading authorized retailer for smartphones, tablets, and tech accessories. Founded in Phnom Penh, we bring you genuine products from top global brands including Apple, Samsung, Google, and more.</p><h3>Our Mission</h3><p>To provide Cambodians with access to the latest technology at fair prices, backed by exceptional after-sales service and genuine product warranties.</p><h3>Why Choose Us?</h3><ul><li>100% Genuine Products</li><li>Official Warranty</li><li>Expert Repair Services</li><li>Free Delivery on orders over $100</li><li>30-Day Return Policy</li></ul>',
            'is_active' => true,
        ]);

        Page::create([
            'title' => 'Privacy Policy',
            'slug' => 'privacy-policy',
            'content' => '<h2>Privacy Policy</h2><p>At We Phone Shop, we take your privacy seriously. This policy describes how we collect, use, and protect your personal information.</p><h3>Information We Collect</h3><p>We collect information you provide when creating an account, placing orders, or contacting us, including name, email, phone number, and delivery address.</p><h3>How We Use Your Information</h3><p>Your information is used to process orders, provide customer support, send order updates, and improve our services. We never sell your personal data to third parties.</p>',
            'is_active' => true,
        ]);

        Page::create([
            'title' => 'Terms & Conditions',
            'slug' => 'terms-conditions',
            'content' => '<h2>Terms & Conditions</h2><p>By using We Phone Shop, you agree to these terms and conditions.</p><h3>Orders & Payments</h3><p>All prices are in USD. We accept cash on delivery, bank transfers, and card payments. Orders are confirmed via email and SMS.</p><h3>Returns & Refunds</h3><p>Products may be returned within 30 days of delivery if unused and in original packaging. Refunds are processed within 5-7 business days.</p><h3>Warranty</h3><p>All products come with official manufacturer warranty. Warranty claims are processed through our repair center.</p>',
            'is_active' => true,
        ]);

        Page::create([
            'title' => 'FAQ',
            'slug' => 'faq',
            'content' => '<h2>Frequently Asked Questions</h2><h3>Do you sell genuine products?</h3><p>Yes, all our products are 100% genuine and come with official manufacturer warranty.</p><h3>How long does delivery take?</h3><p>Delivery within Phnom Penh takes 1-2 business days. Provincial deliveries take 3-5 business days.</p><h3>Can I return a product?</h3><p>Yes, you can return unused products within 30 days. Please contact our support team to initiate a return.</p><h3>Do you offer repair services?</h3><p>Yes, we have an in-house repair center for all major phone brands. Submit a repair request through your account.</p>',
            'is_active' => true,
        ]);
    }
}
