class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.wephoneshop.com/api/v1';
  static const String devBaseUrl = 'http://localhost:8000/api/v1';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/verify-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String socialLogin = '/auth/social';
  static const String me = '/auth/me';
  static const String fcmToken = '/auth/fcm-token';
  static const String resendOtp = '/auth/resend-otp';
  static const String updateProfile = '/auth/profile';
  static const String uploadAvatar = '/auth/avatar';
  static const String changePassword = '/auth/change-password';

  // Home
  static const String home = '/home';
  static const String banners = '/banners';
  static const String flashSalesActive = '/flash-sales/active';

  // Products
  static const String products = '/products';
  static const String productSearch = '/products/search';
  static const String secondhandProducts = '/products/secondhand';
  static const String featuredProducts = '/products/featured';
  static const String newArrivals = '/products/new-arrivals';

  // Brands & Categories
  static const String brands = '/brands';
  static const String categories = '/categories';

  // Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static const String cartCoupon = '/cart/coupon';

  // Checkout & Orders
  static const String checkout = '/checkout';
  static const String orders = '/orders';

  // Payments
  static const String paymentKhqr = '/payments'; // append /{orderNumber}/khqr
  static const String paymentStatus =
      '/payments'; // append /{orderNumber}/status

  // Wishlist
  static const String wishlist = '/wishlist';

  // Reviews
  static const String reviews = '/reviews';

  // Profile
  static const String profile = '/auth/profile';
  static const String profileAvatar = '/profile/avatar';
  static const String profilePassword = '/profile/password';
  static const String loyaltyPoints = '/profile/loyalty-points';
  static const String referral = '/profile/referral';

  // Addresses
  static const String addresses = '/addresses';

  // Repair
  static const String repairs = '/repairs';

  // Notifications
  static const String notifications = '/notifications';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminReports = '/admin/reports';
  static const String adminProducts = '/admin/products';
  static const String adminOrders = '/admin/orders';
  static const String adminUsers = '/admin/users';
  static const String adminInventory = '/admin/inventory';
  static const String adminSettings = '/admin/settings';
}
