class RouteNames {
  RouteNames._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otpVerify = '/otp-verify';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  static const String home = '/home';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String profile = '/profile';

  static const String products = '/products';
  static const String productDetail = '/products/:slug';
  static const String brandProducts = '/brands/:slug/products';
  static const String categoryProducts = '/categories/:slug/products';
  static const String secondhand = '/secondhand';
  static const String search = '/search';

  static const String checkout = '/checkout';
  static const String orderSuccess = '/order-success';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:orderNumber';
  static const String orderTracking = '/orders/:orderNumber/tracking';

  static const String editProfile = '/profile/edit';
  static const String myAddresses = '/profile/addresses';
  static const String loyaltyPoints = '/profile/loyalty-points';
  static const String referral = '/profile/referral';
  static const String changePassword = '/profile/change-password';
  static const String settings = '/profile/settings';
  static const String aboutUs = '/about';
  static const String faq = '/faq';
  static const String wholesaleApply = '/wholesale/apply';

  static const String repairRequest = '/repair/request';
  static const String repairStatus = '/repair/status';
  static const String notifications = '/notifications';
  static const String compare = '/compare';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminOrders = '/admin/orders';
  static const String adminProducts = '/admin/products';
  static const String adminUsers = '/admin/users';
  static const String adminCoupons = '/admin/coupons';
  static const String adminBrands = '/admin/brands';
  static const String adminCategories = '/admin/categories';
}
