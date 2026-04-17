<div align="center">

<img src="https://res.cloudinary.com/kalapak/image/upload/q_auto/f_auto/v1776398264/Copilot_20260417_105450_a5rmfm.png" alt="We Phone Shop Logo" width="120" height="120" style="border-radius: 24px;" />

<h1>We Phone Shop</h1>

<p><strong>A full-stack, production-ready mobile phone e-commerce platform</strong><br/>built with Flutter (cross-platform) + Laravel (REST API) + PostgreSQL</p>

[![Flutter](https://img.shields.io/badge/Flutter-3.35.7-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.9.2-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Laravel](https://img.shields.io/badge/Laravel-13.x-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.3+-777BB4?style=for-the-badge&logo=php&logoColor=white)](https://php.net)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://postgresql.org)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://docker.com)

</div>

---

## 📋 Table of Contents

- [📋 Table of Contents](#-table-of-contents)
- [🌟 Overview](#-overview)
- [✨ Features](#-features)
  - [🛍️ Customer-Facing](#️-customer-facing)
  - [🔐 Authentication](#-authentication)
  - [🛠️ Admin Panel](#️-admin-panel)
- [🧰 Tech Stack](#-tech-stack)
  - [Frontend — Flutter](#frontend--flutter)
  - [Backend — Laravel](#backend--laravel)
  - [Infrastructure](#infrastructure)
- [🏛️ Architecture](#️-architecture)
  - [Frontend — Clean Architecture](#frontend--clean-architecture)
  - [Backend — MVC + Service Layer](#backend--mvc--service-layer)
- [🗄️ Database Schema](#️-database-schema)
- [📡 API Reference](#-api-reference)
  - [Public Endpoints](#public-endpoints)
  - [Authenticated Endpoints (Bearer token required)](#authenticated-endpoints-bearer-token-required)
  - [Admin Endpoints (role: admin / manager / super\_admin)](#admin-endpoints-role-admin--manager--super_admin)
- [🚀 Getting Started](#-getting-started)
  - [Prerequisites](#prerequisites)
  - [Quick Start (Docker)](#quick-start-docker)
  - [Manual Setup](#manual-setup)
    - [Backend (Laravel)](#backend-laravel)
    - [Frontend (Flutter)](#frontend-flutter)
- [🖥️ Admin Panel](#️-admin-panel-1)
- [🔧 Environment Variables](#-environment-variables)
  - [Backend `.env`](#backend-env)
  - [Bakong KHQR Payment](#bakong-khqr-payment)
  - [Frontend — API base URL](#frontend--api-base-url)
- [� Bakong KHQR Payment](#-bakong-khqr-payment)
  - [How It Works](#how-it-works)
  - [Key Technical Details](#key-technical-details)
  - [Backend Files](#backend-files)
  - [Frontend Files](#frontend-files)
  - [Bakong API Endpoints Used](#bakong-api-endpoints-used)
  - [API Response Examples](#api-response-examples)
- [�📸 Screenshots](#-screenshots)
- [🗺️ Roadmap](#️-roadmap)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

---

## 🌟 Overview

**We Phone Shop** is a complete e-commerce solution for mobile phone retail. It delivers a world-class shopping experience across Android, iOS, and Web from a single Flutter codebase, powered by a robust Laravel REST API backend.

The app covers the full customer journey — from browsing products and comparing specs, to cart management, checkout with coupons, order tracking, device repair booking, and post-purchase reviews — all within a sleek, dark-themed UI.

---

## ✨ Features

### 🛍️ Customer-Facing
| Feature | Description |
|---|---|
| **Product Catalog** | Browse phones by brand, category, or keyword with instant search |
| **Product Detail** | Gallery viewer, variant selection (color/storage), reviews & ratings |
| **Product Compare** | Side-by-side spec comparison for up to N products |
| **Smart Search** | Full-text search with filters and suggestions |
| **Wishlist** | Save favourite products, sync across devices |
| **Shopping Cart** | Add/update/remove items, quantity control, persistent cart |
| **Coupon Codes** | Apply discount codes at checkout (fixed / percentage / free shipping) |
| **Checkout** | Multi-step checkout with saved address selection |
| **Order Tracking** | Real-time status timeline (Pending → Processing → Shipped → Delivered) |
| **Order History** | Full order list with detail view and cancellation support |
| **Repair Service** | Book a device repair, track job status with job number |
| **Reviews & Ratings** | Star ratings and text reviews with edit/delete |
| **Notifications** | In-app notification centre with mark-as-read |
| **Addresses** | Manage multiple saved addresses with default selection |
| **Bakong KHQR Payment** | Scan QR to pay via any Bakong-supported bank — auto-detected in real-time |
| **User Profile** | Edit profile, upload avatar, change password, OTP verification |
| **Social Login** | OAuth login support |
| **Banners / Promotions** | Dynamic home-screen banners configured via admin |

### 🔐 Authentication
- Register / Login with email & password
- Forgot password / Reset password flow
- OTP verification
- Social login (OAuth)
- Token-based auth via Laravel Sanctum

### 🛠️ Admin Panel
| Module | Capabilities |
|---|---|
| **Dashboard** | Revenue stats, orders overview, top products, quick actions |
| **Orders** | List, filter by status, detail view, update order status |
| **Products** | Full CRUD with images, variants (color/storage), pricing, stock |
| **Brands** | CRUD with logo upload, active/inactive toggle |
| **Categories** | CRUD with image, active/inactive toggle |
| **Users** | List users, view profile, activate/deactivate accounts |
| **Coupons** | Create percentage/fixed discount codes, usage limits, expiry |
| **Banners** | Upload & manage home screen promotional banners |
| **Repair Requests** | View submissions, assign technician, update job status |
| **Pages** | CMS for static pages (About, Terms, Privacy, etc.) |
| **Contacts** | View contact form submissions, mark as read |
| **Settings** | Global app settings (store name, tax, currency, etc.) |

---

## 🧰 Tech Stack

### Frontend — Flutter
| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | ^8.1.6 | State management (BLoC pattern) |
| `go_router` | ^13.2.0 | Declarative navigation & deep linking |
| `get_it` + `injectable` | ^8.0 / ^2.4 | Dependency injection |
| `dio` | ^5.4.3 | HTTP client with interceptors |
| `hive_flutter` | ^1.1.0 | Local storage & caching |
| `flutter_secure_storage` | ^9.0.0 | Secure token storage |
| `cached_network_image` | ^3.3.1 | Efficient image loading & caching |
| `flutter_animate` | ^4.5.0 | Micro-animations |
| `carousel_slider` | ^4.2.1 | Image carousels |
| `fl_chart` | ^0.68.0 | Charts for admin dashboard |
| `google_maps_flutter` | ^2.6.1 | Maps for address/repair |
| `mobile_scanner` | ^5.1.1 | QR/barcode scanner |
| `image_picker` | ^1.1.2 | Avatar & product image upload |
| `pdf` + `printing` | ^3.11 / ^5.13 | Invoice/receipt PDF export |
| `intl` | 0.20.2 | Internationalisation & date formatting |
| `dartz` | ^0.10.1 | Functional programming (Either / Option) |
| `freezed` + `json_serializable` | ^2.5 / ^6.8 | Data classes & JSON serialisation |

### Backend — Laravel
| Package | Version | Purpose |
|---|---|---|
| `laravel/framework` | ^13.0 | Core framework |
| `laravel/sanctum` | ^4.0 | API token authentication |
| `spatie/laravel-permission` | ^6.0 | Role & permission management |
| `spatie/laravel-medialibrary` | ^11.0 | File & media uploads |
| `spatie/laravel-activitylog` | ^4.0 | Audit logging |
| `laravel/tinker` | ^3.0 | REPL for development |
| `phpunit/phpunit` | ^12.5 | Unit & feature testing |

### Infrastructure
| Service | Technology |
|---|---|
| Database | PostgreSQL 16 |
| ORM | Laravel Eloquent |
| Auth | Laravel Sanctum (Bearer tokens) |
| File Storage | Laravel Storage + Spatie MediaLibrary |
| Containerisation | Docker + Docker Compose |
| DB Admin UI | pgAdmin 4 |
| API Standard | RESTful JSON (versioned at `/api/v1`) |

---

## 🏛️ Architecture

### Frontend — Clean Architecture
```
lib/
├── app/                    # App-level (router, theme, DI bootstrap)
│   ├── theme/              # AppColors, AppTextStyles
│   └── router/             # go_router configuration & route names
├── core/                   # Shared infrastructure
│   ├── di/                 # GetIt injection container
│   ├── network/            # Dio client, interceptors, error handling
│   └── utils/              # Helpers, extensions, constants
├── features/               # Feature modules (one folder per feature)
│   ├── auth/               # Login, register, forgot password, OTP
│   ├── home/               # Home page, banners, featured products
│   ├── products/           # Product list, detail, gallery, variants
│   ├── search/             # Search screen & filters
│   ├── categories/         # Category browsing
│   ├── cart/               # Cart management
│   ├── checkout/           # Checkout flow & address selection
│   ├── orders/             # Order history & tracking
│   ├── wishlist/           # Wishlist
│   ├── compare/            # Product comparison
│   ├── profile/            # User profile & settings
│   ├── notifications/      # Notification centre
│   ├── repair/             # Repair booking & tracking
│   ├── admin/              # Admin panel (dashboard, CRUD pages)
│   └── splash/             # Splash / onboarding screen
└── shared/                 # Shared widgets, models, services
```

Each feature follows **Clean Architecture layers**:
```
feature/
├── data/           # API services, DTOs, repositories (impl)
├── domain/         # Entities, use-cases, repository interfaces
└── presentation/   # BLoC, pages, widgets
```

### Backend — MVC + Service Layer
```
app/
├── Http/Controllers/Api/V1/        # Public & authenticated controllers
│   └── Admin/                      # Admin-only controllers
├── Models/                         # Eloquent models (24 tables)
├── Services/                       # Business logic layer
├── Repositories/                   # Data access layer
├── Requests/                       # Form request validation
└── Resources/                      # API resource transformers
```

---

## 🗄️ Database Schema

The database contains **24 tables** covering the full e-commerce domain:

| Group | Tables |
|---|---|
| **Users & Auth** | `users`, `personal_access_tokens`, `addresses` |
| **Catalogue** | `brands`, `categories`, `products`, `product_images`, `product_variants` |
| **Commerce** | `carts`, `cart_items`, `orders`, `order_items`, `order_status_histories`, `payments` |
| **Marketing** | `coupons`, `banners`, `wishlists`, `compare_items` |
| **Engagement** | `reviews`, `notifications`, `contacts` |
| **Services** | `repair_requests`, `repair_status_histories` |
| **CMS** | `pages`, `settings` |
| **System** | `cache`, `jobs` |

---

## 📡 API Reference

Base URL: `http://localhost:8000/api/v1`

### Public Endpoints
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/auth/register` | Register new account |
| `POST` | `/auth/login` | Login → returns Bearer token |
| `POST` | `/auth/forgot-password` | Send password reset email |
| `POST` | `/auth/reset-password` | Reset with token |
| `POST` | `/auth/social-login` | OAuth login |
| `GET` | `/brands` | List all brands |
| `GET` | `/categories` | List all categories |
| `GET` | `/products` | Product listing (paginated, filterable) |
| `GET` | `/products/featured` | Featured products |
| `GET` | `/products/search` | Full-text search |
| `GET` | `/products/{slug}` | Product detail |
| `GET` | `/banners` | Active banners |
| `GET` | `/reviews/{productId}` | Product reviews |
| `POST` | `/contacts` | Submit contact form |

### Authenticated Endpoints (Bearer token required)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/auth/profile` | Get current user |
| `PUT` | `/auth/profile` | Update profile |
| `POST` | `/auth/avatar` | Upload avatar |
| `PUT` | `/auth/change-password` | Change password |
| `POST` | `/auth/verify-otp` | Verify OTP |
| `GET/POST/PUT/DELETE` | `/cart/*` | Cart management |
| `POST` | `/cart/coupon` | Apply coupon |
| `POST` | `/checkout` | Place order |
| `GET` | `/orders` | Order history |
| `GET` | `/orders/{orderNumber}` | Order detail |
| `GET` | `/orders/{orderNumber}/track` | Order tracking |
| `POST` | `/orders/{orderNumber}/cancel` | Cancel order |
| `POST` | `/payments/{orderNumber}/khqr` | Generate KHQR QR code for payment |
| `GET` | `/payments/{orderNumber}/status` | Poll payment status (auto-detect) |
| `POST` | `/payments/{orderNumber}/confirm` | Manual payment confirmation |
| `GET/POST/DELETE` | `/wishlist/*` | Wishlist management |
| `GET/POST/DELETE` | `/compare/*` | Compare list |
| `POST/PUT/DELETE` | `/reviews` | Manage reviews |
| `GET/PUT/DELETE` | `/notifications/*` | Notifications |
| `GET/POST` | `/repairs` | Repair requests |
| `GET` | `/repairs/{jobNumber}` | Repair detail |
| `CRUD` | `/addresses` | Address book |

### Admin Endpoints (role: admin / manager / super_admin)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/admin/dashboard` | Stats & analytics |
| `CRUD` | `/admin/brands` | Brands management |
| `CRUD` | `/admin/categories` | Categories management |
| `CRUD` | `/admin/products` | Products management |
| `CRUD` | `/admin/coupons` | Coupon management |
| `CRUD` | `/admin/banners` | Banner management |
| `GET/PUT` | `/admin/orders/*` | Orders & status update |
| `GET/PUT` | `/admin/repairs/*` | Repair requests |
| `GET/PUT` | `/admin/users/*` | User management |
| `CRUD` | `/admin/pages` | CMS pages |
| `GET/PUT` | `/admin/contacts/*` | Contact messages |
| `GET/PUT` | `/admin/settings` | App settings |

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version | Install |
|---|---|---|
| Flutter SDK | ≥ 3.35.7 | [flutter.dev/docs/get-started](https://flutter.dev/docs/get-started/install) |
| Dart SDK | ≥ 3.9.2 | Bundled with Flutter |
| PHP | ≥ 8.3 | [php.net](https://php.net) |
| Composer | ≥ 2.x | [getcomposer.org](https://getcomposer.org) |
| Node.js | ≥ 20.x | [nodejs.org](https://nodejs.org) |
| Docker + Compose | Latest | [docker.com](https://docker.com) |
| PostgreSQL | 16 | Via Docker (recommended) |

---

### Quick Start (Docker)

The fastest way to run the entire stack with a single command:

```bash
# 1. Clone the repository
git clone https://github.com/your-username/we_phone_shop.git
cd we_phone_shop

# 2. Start the backend + database
docker compose up -d

# 3. Run backend migrations and seeders
docker exec wephoneshop_backend php artisan migrate --seed

# 4. Install Flutter dependencies and run the app
cd frontend
flutter pub get
flutter run -d chrome --web-port=3000
```

| Service | URL |
|---|---|
| Flutter Web App | http://localhost:3000 |
| Laravel API | http://localhost:8000 |
| pgAdmin | http://localhost:5050 |

> **pgAdmin credentials:** `admin@wephoneshop.com` / `admin123`

---

### Manual Setup

#### Backend (Laravel)

```bash
cd backend

# Install PHP dependencies
composer install

# Copy environment file and configure
cp .env.example .env
# → Edit .env: set DB_HOST, DB_DATABASE, DB_USERNAME, DB_PASSWORD

# Generate application key
php artisan key:generate

# Run migrations
php artisan migrate

# (Optional) Seed the database with sample data
php artisan db:seed

# Install Node.js dependencies and build assets
npm install
npm run build

# Start the development server
php artisan serve --port=8000
```

#### Frontend (Flutter)

```bash
cd frontend

# Install Flutter dependencies
flutter pub get

# Run code generation (models, DI, etc.)
dart run build_runner build --delete-conflicting-outputs

# Run on Chrome (Web)
flutter run -d chrome --web-port=3000

# Run on Android emulator
flutter run -d android

# Run on iOS simulator
flutter run -d ios
```

---

## 🖥️ Admin Panel

The admin panel is built directly inside the Flutter app. Access it by logging in with an account that has the `super_admin`, `admin`, or `manager` role.

| Page | Route |
|---|---|
| Dashboard | `/admin/dashboard` |
| Orders | `/admin/orders` |
| Products | `/admin/products` |
| Brands | `/admin/brands` |
| Categories | `/admin/categories` |
| Users | `/admin/users` |
| Coupons | `/admin/coupons` |

**Admin features:**
- 📊 Real-time dashboard with revenue, orders, and top products
- 🔄 Drag-and-drop order status pipeline
- 🏷️ Complete product CRUD with image gallery and variant management
- 👥 User management with activate/deactivate controls
- 🎟️ Coupon engine (percentage, fixed, free shipping) with usage tracking
- 🔧 Repair job assignment and status management

---

## 🔧 Environment Variables

### Backend `.env`

```env
APP_NAME="We Phone Shop"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:8000

DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=we_phone_shop
DB_USERNAME=wephoneshop
DB_PASSWORD=secret123

CACHE_STORE=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync

SANCTUM_STATEFUL_DOMAINS=localhost:3000
```

### Bakong KHQR Payment

```env
BAKONG_BASE_URL=https://api-bakong.nbc.gov.kh
BAKONG_TOKEN=<your-bakong-api-token>
BAKONG_RECEIVE_ACCOUNT=your_account@bank
BAKONG_MERCHANT_NAME="We Phone Shop"
BAKONG_MERCHANT_CITY="Phnom Penh"
BAKONG_CURRENCY=KHR
BAKONG_EXPIRES_IN=300
BAKONG_WEBHOOK_SECRET=
BAKONG_VERIFY_SSL=false
BAKONG_CA_BUNDLE=
BAKONG_MOCK=true
```

| Variable | Description |
|---|---|
| `BAKONG_TOKEN` | API token from [Bakong Developer Portal](https://bakong.nbc.gov.kh) |
| `BAKONG_RECEIVE_ACCOUNT` | Your registered Bakong account ID (e.g. `name@aba`, `name@wing`, `name@bkrt`) |
| `BAKONG_MOCK` | `true` = generate QR locally (still uses real API for payment detection); `false` = full Bakong API |
| `BAKONG_EXPIRES_IN` | QR code expiration time in seconds (default: 300 = 5 minutes) |
| `BAKONG_VERIFY_SSL` | Set `false` if running in Docker without updated CA certificates |

### Frontend — API base URL

In `frontend/lib/core/network/` (or `.env` equivalent), set:
```
API_BASE_URL=http://localhost:8000/api/v1
```

---

## � Bakong KHQR Payment

We Phone Shop integrates with Cambodia's **Bakong KHQR** payment system by the National Bank of Cambodia (NBC). Customers can pay by scanning a QR code with any Bakong-supported banking app.

### How It Works

```
┌─────────────┐     ┌──────────────┐     ┌──────────────────┐
│   Flutter    │────>│  Laravel API │────>│  Bakong NBC API  │
│   (Client)   │<────│  (Backend)   │<────│  (Payment Check) │
└─────────────┘     └──────────────┘     └──────────────────┘
```

**Step-by-step flow:**

1. **Checkout** — Customer places an order and selects "Bakong KHQR" as payment method
2. **QR Generation** — Backend generates a KHQR-compliant QR code (EMVCo format) containing:
   - Merchant account ID (Tag 29)
   - Payment amount & currency (KHR)
   - Order number (Tag 62)
   - Timestamp with expiration (Tag 99)
   - CRC16-CCITT checksum
3. **QR Display** — Flutter app shows the QR code with a 5-minute countdown timer
4. **Customer Pays** — Customer scans QR with any Bakong-supported bank app (ABA, ACLEDA, Wing, etc.) and completes payment
5. **Auto-Detection** — Frontend polls `GET /payments/{orderNumber}/status` every 5 seconds
6. **Bakong Verification** — Backend calls `POST /v1/check_transaction_by_md5` on the real Bakong API with `md5(qr_string)`
7. **Confirmation** — When Bakong returns `responseCode: 0` (transaction found), backend marks order as **paid** and returns confirmation
8. **Success** — Flutter app displays "Payment Successful!" dialog automatically

### Key Technical Details

| Component | Detail |
|---|---|
| QR Format | EMVCo KHQR (Bakong standard) |
| Payment Detection | Real-time polling via Bakong `check_transaction_by_md5` API |
| MD5 Tracking | `md5(qr_code_string)` — matches how Bakong indexes transactions |
| Polling Interval | Every 5 seconds |
| QR Expiration | 5 minutes (configurable via `BAKONG_EXPIRES_IN`) |
| Mock Mode | `BAKONG_MOCK=true` generates QR locally, but **still uses real Bakong API** for payment detection |
| Currency | KHR (Cambodian Riel) — no decimal places |
| Supported Banks | Any Bakong-member bank (ABA, ACLEDA, Wing, Canadia, BRED, Prince, etc.) |

### Backend Files

| File | Purpose |
|---|---|
| `app/Services/BakongKhqrService.php` | QR generation (mock & real) + payment status check via Bakong API |
| `app/Http/Controllers/Api/V1/PaymentController.php` | API endpoints: generate KHQR, check status, webhook, manual confirm |
| `config/services.php` | Bakong configuration mapping from `.env` |
| `routes/api.php` | Payment route definitions |

### Frontend Files

| File | Purpose |
|---|---|
| `lib/features/checkout/presentation/pages/khqr_payment_page.dart` | QR display, countdown timer, polling, success dialog |
| `lib/features/checkout/presentation/bloc/checkout_bloc.dart` | BLoC: handles payment status polling events |
| `lib/features/checkout/data/datasources/checkout_remote_datasource.dart` | API calls to backend payment endpoints |

### Bakong API Endpoints Used

| Endpoint | Method | Purpose |
|---|---|---|
| `/v1/generate_deeplink` | POST | Generate QR + deeplink (real mode only) |
| `/v1/check_transaction_by_md5` | POST | Check if payment was completed for a given QR md5 hash |

### API Response Examples

**Transaction not found (pending):**
```json
{
  "responseCode": 1,
  "responseMessage": "Transaction could not be found.",
  "errorCode": 1,
  "data": null
}
```

**Transaction confirmed (paid):**
```json
{
  "responseCode": 0,
  "responseMessage": "Success",
  "errorCode": null,
  "data": {
    "hash": "33b0cebfd398d83fc3ad...",
    "fromAccountId": "user@abaa",
    "toAccountId": "vanna_khat@bkrt",
    "currency": "KHR",
    "amount": 249,
    "createdDateMs": 1776441603000,
    "acknowledgedDateMs": 1776441605000
  }
}
```

---

## �📸 Screenshots

> Coming soon — screenshots of the customer app and admin panel.

---

## 🗺️ Roadmap

- [x] Bakong KHQR payment integration (real-time auto-detection)
- [ ] Push notifications (FCM)
- [ ] Dark / Light theme toggle
- [ ] Multi-language (i18n) support
- [ ] Additional payment gateways (Stripe / PayPal)
- [ ] Real-time order tracking with map
- [ ] Product barcode scanning
- [ ] Analytics dashboard (advanced charts)
- [ ] CI/CD pipeline with GitHub Actions

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'feat: add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

Please follow the [Conventional Commits](https://www.conventionalcommits.org/) specification for commit messages.

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

Made with ❤️ using Flutter & Laravel

</div>
