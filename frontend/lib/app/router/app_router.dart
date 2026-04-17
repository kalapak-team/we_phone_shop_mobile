import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'route_names.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/splash/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/otp_verify_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/order_success_page.dart';
import '../../features/orders/presentation/pages/order_list_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/order_tracking_page.dart';
import '../../features/wishlist/presentation/pages/wishlist_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/my_addresses_page.dart';
import '../../features/profile/presentation/pages/change_password_page.dart';
import '../../features/profile/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/about_page.dart';
import '../../features/profile/presentation/pages/faq_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/repair/presentation/pages/repair_request_page.dart';
import '../../features/repair/presentation/pages/repair_status_page.dart';
import '../../features/compare/presentation/pages/compare_page.dart';
import '../../shared/widgets/bottom_nav/main_bottom_nav.dart';
import '../../features/admin/presentation/widgets/admin_shell.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_orders_page.dart';
import '../../features/admin/presentation/pages/admin_products_page.dart';
import '../../features/admin/presentation/pages/admin_users_page.dart';
import '../../features/admin/presentation/pages/admin_coupons_page.dart';
import '../../features/admin/presentation/pages/admin_brands_categories_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();
final _adminNavigatorKey = GlobalKey<NavigatorState>();

/// Routes that require the user to be authenticated.
bool _requiresAuth(String location) =>
    location.startsWith('/profile') ||
    location.startsWith('/checkout') ||
    location.startsWith('/orders') ||
    location.startsWith('/notifications');

bool _requiresAdmin(String location) => location.startsWith('/admin');

/// ChangeNotifier that fires only when the auth status is definitively
/// resolved (authenticated or unauthenticated), so GoRouter's [redirect]
/// is not triggered by transient states like [AuthLoading] or [AuthError].
/// Firing on loading states would cause the router to redirect mid-frame,
/// producing History.pushState null errors and duplicate-key crashes.
class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(Stream<AuthState> stream) {
    _sub = stream.listen((state) {
      if (state is AuthAuthenticated || state is AuthUnauthenticated) {
        notifyListeners();
      }
    });
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Creates the application router wired to [authBloc] and [authNotifier].
/// Call this once in [App._AppState.initState].
GoRouter createAppRouter(AuthBloc authBloc, AuthRouterNotifier authNotifier) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is AuthAuthenticated;
      final isChecking = authState is AuthInitial || authState is AuthLoading;
      final location = state.matchedLocation;

      // While auth status is still being resolved, keep showing the splash
      // screen so the user never sees a protected page flash.
      if (isChecking) {
        return location == RouteNames.splash ? null : RouteNames.splash;
      }

      // Auth resolved: leave the splash screen (handles both authenticated
      // and unauthenticated users so only the router triggers the navigation,
      // avoiding double History.pushState calls when BlocListeners also fire).
      if (location == RouteNames.splash) {
        return RouteNames.home;
      }

      // Unauthenticated user trying to reach a protected route → login.
      if (!isAuthenticated && _requiresAuth(location)) {
        return RouteNames.login;
      }

      // Admin-only route guard.
      if (_requiresAdmin(location)) {
        if (!isAuthenticated) return RouteNames.login;
        final user = (authBloc.state as AuthAuthenticated).user;
        final role = user.role as String? ?? '';
        if (role != 'admin' && role != 'super_admin' && role != 'manager') {
          return RouteNames.home;
        }
      }

      // Already authenticated user navigating to login or register → home.
      if (isAuthenticated &&
          (location == RouteNames.login || location == RouteNames.register)) {
        return RouteNames.home;
      }

      return null;
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, __) => const SplashPage()),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginPage()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.otpVerify,
        builder: (_, state) =>
            OtpVerifyPage(phone: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, state, child) => _MainScaffold(child: child),
        routes: [
          GoRoute(path: RouteNames.home, builder: (_, __) => const HomePage()),
          GoRoute(
            path: RouteNames.categories,
            builder: (_, __) => const CategoriesPage(),
          ),
          GoRoute(path: RouteNames.cart, builder: (_, __) => const CartPage()),
          GoRoute(
            path: RouteNames.wishlist,
            builder: (_, __) => const WishlistPage(),
          ),
          GoRoute(
            path: RouteNames.profile,
            builder: (_, __) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.products,
        builder: (_, state) => ProductListPage(
          brandSlug: state.uri.queryParameters['brand'],
          categorySlug: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: RouteNames.productDetail,
        builder: (_, state) =>
            ProductDetailPage(slug: state.pathParameters['slug']!),
      ),
      GoRoute(path: RouteNames.search, builder: (_, __) => const SearchPage()),
      GoRoute(
        path: RouteNames.checkout,
        builder: (_, __) => const CheckoutPage(),
      ),
      GoRoute(
        path: RouteNames.orderSuccess,
        builder: (_, state) =>
            OrderSuccessPage(orderNumber: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: RouteNames.orders,
        builder: (_, __) => const OrderListPage(),
      ),
      GoRoute(
        path: RouteNames.orderDetail,
        builder: (_, state) =>
            OrderDetailPage(orderNumber: state.pathParameters['orderNumber']!),
      ),
      GoRoute(
        path: RouteNames.orderTracking,
        builder: (_, state) => OrderTrackingPage(
          orderNumber: state.pathParameters['orderNumber']!,
        ),
      ),
      GoRoute(
        path: RouteNames.editProfile,
        builder: (_, __) => const EditProfilePage(),
      ),
      GoRoute(
        path: RouteNames.myAddresses,
        builder: (_, __) => const MyAddressesPage(),
      ),
      GoRoute(
        path: RouteNames.changePassword,
        builder: (_, __) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (_, __) => const SettingsPage(),
      ),
      GoRoute(path: RouteNames.aboutUs, builder: (_, __) => const AboutPage()),
      GoRoute(path: RouteNames.faq, builder: (_, __) => const FaqPage()),
      GoRoute(
        path: RouteNames.notifications,
        builder: (_, __) => const NotificationsPage(),
      ),
      GoRoute(
        path: RouteNames.repairRequest,
        builder: (_, __) => const RepairRequestPage(),
      ),
      GoRoute(
        path: RouteNames.repairStatus,
        builder: (_, state) =>
            RepairStatusPage(jobNumber: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: RouteNames.compare,
        builder: (_, __) => const ComparePage(),
      ),
      ShellRoute(
        navigatorKey: _adminNavigatorKey,
        builder: (_, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.adminDashboard,
            builder: (_, __) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: RouteNames.adminOrders,
            builder: (_, __) => const AdminOrdersPage(),
          ),
          GoRoute(
            path: RouteNames.adminProducts,
            builder: (_, __) => const AdminProductsPage(),
          ),
          GoRoute(
            path: RouteNames.adminUsers,
            builder: (_, __) => const AdminUsersPage(),
          ),
          GoRoute(
            path: RouteNames.adminCoupons,
            builder: (_, __) => const AdminCouponsPage(),
          ),
          GoRoute(
            path: RouteNames.adminBrands,
            builder: (_, __) => const AdminBrandsPage(),
          ),
          GoRoute(
            path: RouteNames.adminCategories,
            builder: (_, __) => const AdminCategoriesPage(),
          ),
        ],
      ),
    ],
  );
}

class _MainScaffold extends StatefulWidget {
  final Widget child;

  const _MainScaffold({required this.child});

  @override
  State<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<_MainScaffold> {
  int _currentIndex = 0;

  static const _routes = [
    RouteNames.home,
    RouteNames.categories,
    RouteNames.cart,
    RouteNames.wishlist,
    RouteNames.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: MainBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          context.go(_routes[index]);
        },
      ),
    );
  }
}
